# frozen_string_literal: true

require 'cgi'
require 'uri'
require 'pathname'

root = File.expand_path('../_site', __dir__)
abort 'Build _site before checking it' unless File.file?(File.join(root, 'index.html'))
errors = []
Dir.glob(File.join(root, '**', '*.html')).each do |page|
  File.read(page, encoding: 'UTF-8').scan(/\b(?:href|src)="([^"]+)"/) do |match|
    url = CGI.unescapeHTML(match.first)
    begin
      uri = URI.parse(url)
      next if uri.scheme || uri.host || uri.path.to_s.empty?
      next if %w[/ravan/ /post-lattice-explorer/].any? { |prefix| uri.path.start_with?(prefix) }
      path = URI::DEFAULT_PARSER.unescape(uri.path)
      target = path.start_with?('/') ? File.join(root, path.delete_prefix('/')) : File.expand_path(path, File.dirname(page))
      target = File.join(target, 'index.html') if File.directory?(target)
      errors << "#{Pathname.new(page).relative_path_from(Pathname.new(root))}: missing #{url}" unless File.file?(target)
    rescue URI::InvalidURIError
      errors << "#{page}: malformed URL #{url}"
    end
  end
end
%w[ravan post-lattice-explorer].each do |app|
  errors << "Build shadows independent app /#{app}/" if File.exist?(File.join(root, app))
end
abort errors.join("\n") unless errors.empty?
puts 'Generated local links, assets, and independent app routes passed.'
