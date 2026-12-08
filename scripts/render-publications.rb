# frozen_string_literal: true

require 'bibtex'
require 'cgi'
require 'fileutils'
require 'uri'

# The bibliography is the source; the HTML include is an ignored build artifact.
module Publications
  class Invalid < StandardError; end

  TYPES = {
    'book' => ['Bk', 'Book'],
    'journal' => ['Jn', 'Journal paper'],
    'conference' => ['Cf', 'Conference publication'],
    'chapter' => ['Ch', 'Book chapter'],
    'report' => ['TR', 'Technical report or preprint'],
    'preprint' => [nil, 'Under submission'],
    'presentation' => [nil, 'Short presentation']
  }.freeze
  BIB_TYPES = {
    article: 'journal', inproceedings: 'conference', conference: 'conference',
    incollection: 'chapter', inbook: 'chapter', book: 'book', proceedings: 'book',
    techreport: 'report', report: 'report', unpublished: 'preprint', misc: 'preprint'
  }.freeze
  LOCAL_FIELDS = %i[publication_type omitted omission_reason classification_review
                    status format arxiv arxiv_label pdf pdf_label award award_url
                    publisher_url].freeze

  module_function

  def raw(entry, field)
    # Cross-references inherit bibliographic fields, not website display flags.
    value = LOCAL_FIELDS.include?(field) ? entry.fields[field] : entry[field]
    value.to_s.strip
  end

  def text(entry, field)
    LaTeX.decode(raw(entry, field)).gsub(/\s+/, ' ').strip
  end

  def escape(value)
    CGI.escapeHTML(value.to_s)
  end

  def link(label, url = '')
    return escape(label) if url.empty?

    uri = URI.parse(url)
    unless %w[http https].include?(uri.scheme) && uri.host ||
           uri.scheme.nil? && url.start_with?('/') && !url.start_with?('//')
      raise Invalid, "Unsupported link URL: #{url.inspect}"
    end
    %(<a href="#{escape(url)}">#{escape(label)}</a>)
  rescue URI::InvalidURIError
    raise Invalid, "Invalid link URL: #{url.inspect}"
  end

  def names(entry, field)
    value = entry[field]
    return '' unless value
    raise Invalid, "#{entry.key}: malformed #{field} names" unless value.is_a?(BibTeX::Names)

    people = value.map { |name| LaTeX.decode(name.display_order).strip }
    raise Invalid, "#{entry.key}: empty #{field} name" if people.empty? || people.any?(&:empty?)
    return people.first if people.length == 1
    return people.join(' and ') if people.length == 2

    people[0...-1].join(', ') + ', and ' + people.last
  end

  def kind(entry)
    override = raw(entry, :publication_type)
    override.empty? ? BIB_TYPES[entry.type] : override
  end

  def parse(source)
    # BibTeX-Ruby otherwise silently renames duplicate citation keys.
    keys = BibTeX::Lexer.new.analyse(source).stack.select { |token| token[0] == :KEY }.map(&:last)
    duplicates = keys.group_by(&:itself).select { |_, matches| matches.length > 1 }.keys
    raise Invalid, "Duplicate citation keys: #{duplicates.join(', ')}" unless duplicates.empty?

    bibliography = BibTeX.parse(source, allow_missing_keys: false, include: [:errors])
    raise Invalid, bibliography.errors.map(&:to_s).join("\n") if bibliography.errors?
    bibliography.replace.join
    entries = bibliography.entries.values
    raise Invalid, 'The bibliography contains no entries' if entries.empty?

    entries.each do |entry|
      raise Invalid, "#{entry.key}: citation keys must contain only letters, digits, _, -, :, ., /, or +" unless entry.key.match?(/\A[A-Za-z0-9_:.\/+\-]+\z/)
      raise Invalid, "#{entry.key}: unsupported publication type #{entry.type.inspect}" unless TYPES.key?(kind(entry))
      raise Invalid, "#{entry.key}: missing title" if text(entry, :title).empty?
      raise Invalid, "#{entry.key}: missing author or editor" if names(entry, :author).empty? && names(entry, :editor).empty?
      status = raw(entry, :status)
      raise Invalid, "#{entry.key}: unknown status #{status.inspect}" unless ['', 'under-submission', 'forthcoming'].include?(status)
      year = raw(entry, :year)
      unless year.match?(/\A\d{4}\z/) || year.empty? && status == 'forthcoming'
        raise Invalid, "#{entry.key}: supply a four-digit year (or omit it for forthcoming work)"
      end
      unless ['', 'true', 'false'].include?(raw(entry, :omitted))
        raise Invalid, "#{entry.key}: omitted must be true or false"
      end
      if %w[journal conference chapter].include?(kind(entry)) && venue(entry).empty?
        raise Invalid, "#{entry.key}: missing journal or booktitle"
      end
    end
    entries
  rescue BibTeX::ParseError, BibTeX::ArgumentError => error
    raise Invalid, error.message
  end

  def venue(entry)
    case kind(entry)
    when 'book' then text(entry, :publisher)
    when 'report' then [text(entry, :institution), text(entry, :type)].reject(&:empty?).join(' ').then { |s| s.empty? ? 'Technical Report' : s }
    else
      value = text(entry, :journal)
      value.empty? ? text(entry, :booktitle) : value
    end
  end

  def citation(entry)
    publication_type = kind(entry)
    year = raw(entry, :year)
    authors = names(entry, :author)
    editorial = authors.empty?
    result = escape(editorial ? names(entry, :editor) : authors)
    result += ', eds' if editorial
    result += " (#{escape(year)})" unless year.empty?
    title = text(entry, :title)
    result += ". <strong>#{escape(title)}</strong>"
    result += '.' unless title.end_with?('.', '?', '!')
    venue_text = venue(entry)
    unless venue_text.empty?
      result += ' '
      if publication_type == 'chapter'
        result += 'In: '
        editors = names(entry, :editor)
        result += "#{escape(editors)} (eds.), " unless editors.empty?
      elsif raw(entry, :format) == 'extended-abstract'
        result += 'Extended abstract presented at '
      elsif raw(entry, :format) == 'short-presentation'
        result += 'Short presentation at '
      end
      event = text(entry, :eventtitle)
      # Imported booktitles often already include the year.
      if %w[conference presentation].include?(publication_type) && event.empty? && !year.empty? && !venue_text.include?(year)
        venue_text += " #{year}"
      end
      url = raw(entry, :url)
      doi = raw(entry, :doi)
      url = "https://doi.org/#{doi.sub(%r{\Ahttps?://(?:dx\.)?doi\.org/}, '')}" if url.empty? && !doi.empty?
      result += "<em>#{link(venue_text, publication_type == 'report' ? '' : url)}</em>"
      volume = text(entry, :volume)
      unless volume.empty?
        result += " #{escape(volume)}"
        number = text(entry, :number)
        result += "(#{escape(number)})" unless number.empty? || publication_type == 'report'
        article = text(entry, :eid)
        result += ":#{escape(article)}" unless article.empty?
      end
      result += " (#{escape(event)}#{year.empty? ? '' : ' ' + escape(year)})" unless event.empty?
      if publication_type == 'report' && !raw(entry, :number).empty?
        result += ' ' + link(text(entry, :number), url)
      end
      publisher = text(entry, :publisher)
      if publication_type != 'book' && !publisher.empty?
        result += '. ' + link(publisher, raw(entry, :publisher_url))
      end
      pages = text(entry, :pages)
      result += (publication_type == 'chapter' ? ', pp. ' : ': ') + escape(pages) unless pages.empty?
      note = text(entry, :note)
      result += " (#{escape(note)})" unless note.empty?
      result += '.'
    end
    result += ' Under submission' if raw(entry, :status) == 'under-submission'
    supplements = []
    arxiv = raw(entry, :arxiv)
    if arxiv.empty? && raw(entry, :archiveprefix).downcase == 'arxiv'
      arxiv = raw(entry, :eprint)
    end
    arxiv = "https://arxiv.org/abs/#{arxiv}" unless arxiv.empty? || arxiv.start_with?('http://', 'https://')
    supplements << link(text(entry, :arxiv_label).empty? ? 'arxiv' : text(entry, :arxiv_label), arxiv) unless arxiv.empty?
    pdf = raw(entry, :pdf)
    supplements << link(text(entry, :pdf_label).empty? ? 'pdf' : text(entry, :pdf_label), pdf) unless pdf.empty?
    result += supplements.map { |supplement| " (#{supplement})" }.join + '.' unless supplements.empty?
    award = text(entry, :award)
    result += ' <strong>🥇</strong><mark>' + link(award, raw(entry, :award_url)) + '</mark>' unless award.empty?
    result
  end

  def render(source)
    output = ['<!-- Generated from publications.bib; do not edit. -->']
    last_heading = nil
    parse(source).each do |entry|
      next if raw(entry, :omitted) == 'true'
      heading = { 'under-submission' => 'Under submission', 'forthcoming' => 'To appear' }.fetch(raw(entry, :status), raw(entry, :year))
      if heading != last_heading
        output << '</ul>' if last_heading
        output << %(<p class="publication-heading">#{escape(heading)}:</p>) << '<ul class="publications">'
        last_heading = heading
      end
      marker, label = TYPES.fetch(kind(entry))
      classes = 'publication' + (marker ? '' : ' publication-unmarked')
      flags = raw(entry, :classification_review).empty? ? '' : ' data-classification-review="true"'
      tile = marker ? %(<abbr class="publication-marker" data-publication-type="#{marker}" title="#{label}" aria-label="#{label}">#{marker}</abbr>) : ''
      output << %(<li id="#{escape(entry.key)}" data-publication-id="#{escape(entry.key)}" class="#{classes}"#{flags}>#{tile}<span class="citation">#{citation(entry)}</span></li>)
    end
    output << '</ul>' if last_heading
    output.join("\n") + "\n"
  end

  def write(source_path, output_path)
    html = render(File.read(source_path, encoding: 'UTF-8'))
    return if File.exist?(output_path) && File.read(output_path, encoding: 'UTF-8') == html
    FileUtils.mkdir_p(File.dirname(output_path))
    File.write(output_path + '.tmp', html, encoding: 'UTF-8')
    File.rename(output_path + '.tmp', output_path)
  end
end

if $PROGRAM_NAME == __FILE__
  root = File.expand_path('..', __dir__)
  source = File.join(root, 'publications.bib')
  output = File.join(root, '_includes', 'generated-publications.html')
  begin
    raise Publications::Invalid, 'Usage: render-publications.rb [--check | --watch]' unless (ARGV - %w[--check --watch]).empty? && ARGV.length <= 1
    if ARGV.include?('--check')
      Publications.render(File.read(source, encoding: 'UTF-8'))
      puts 'Publication syntax, fields, citation keys, and link URLs passed.'
    else
      Publications.write(source, output)
      if ARGV.include?('--watch')
        previous = File.read(source)
        loop do
          sleep 1
          current = File.read(source)
          next if current == previous
          previous = current
          begin
            Publications.write(source, output)
          rescue Publications::Invalid => error
            warn "Publication update rejected: #{error.message}"
          end
        end
      end
    end
  rescue Publications::Invalid => error
    warn "publications.bib: #{error.message}"
    exit 1
  end
end
