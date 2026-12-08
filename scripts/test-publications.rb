# frozen_string_literal: true

require_relative 'render-publications'
require 'tmpdir'
BibTeX.log.level = Logger::FATAL # Malformed-input checks below intentionally exercise the parser.

def assert(condition, message)
  raise message unless condition
end

def rejects(source, expected)
  begin
    Publications.render(source)
  rescue Publications::Invalid => error
    assert(error.message.include?(expected), "Expected #{expected.inspect}; got #{error.message}")
    return
  end
  raise "Accepted invalid bibliography: #{expected}"
end

fixture = <<~'BIB'
  @string{venue = "Proceedings of Tests"}
  @comment{This entry is intentionally ignored: @book{unused}}
  @inproceedings{later-year-first,
    author = {ten Cate, B. and Kapp{\'e}, T.},
    title = {An {API} & <example>},
    year = {2025}, booktitle = venue,
    arxiv = {2501.12345}, pdf = {/assets/paper.pdf},
    award = {An award}, award_url = {https://example.org/award}
  }
  @article{newer-year-second,
    author = {{The Research Group}}, title = {A newer paper},
    year = {2027}, journal = {Journal of Tests},
    volume = {9}, number = {2}, eid = {12}, pages = {1--10},
    doi = {10.1000/example}
  }
  @article{forthcoming,
    author = {A. Author}, title = {Future paper}, status = {forthcoming}, journal = {Journal}
  }
  @unpublished{submission,
    author = {A. Author}, title = {Submitted paper?}, year = {2026}, status = {under-submission}
  }
  @misc{archived,
    author = {A. Author}, title = {Hidden archived record}, year = {2020}, omitted = {true}
  }
BIB

html = Publications.render(fixture)
assert(html.index('later-year-first') < html.index('newer-year-second'), 'File order was not retained')
assert(html.include?('B. ten Cate and T. Kappé'), 'BibTeX name order or LaTeX accents were lost')
assert(html.include?('An API &amp; &lt;example&gt;'), 'Titles must be decoded and HTML escaped')
assert(html.include?('Proceedings of Tests 2025'), 'String macro or conference year missing')
assert(html.include?('https://doi.org/10.1000/example'), 'DOI link missing')
assert(html.include?('https://arxiv.org/abs/2501.12345'), 'arXiv identifier was not linked')
assert(html.include?('9(2):12: 1–10'), 'Journal volume, issue, article number, or pages missing')
assert(html.include?('To appear:') && html.include?('Under submission:'), 'Status headings missing')
assert(html.include?('<mark><a href="https://example.org/award">An award</a></mark>'), 'Award missing')
assert(!html.include?('Hidden archived record') && !html.include?('id="unused"'), 'Archived/comment content displayed')

inherited = Publications.render(<<~'BIB')
  @incollection{chapter, author={Author, A.}, title={Chapter}, crossref={parent}}
  @book{parent, editor={Editor, E.}, title={Book}, publisher={Publisher}, year={2026}, omitted={true}}
BIB
assert(inherited.include?('id="chapter"') && !inherited.include?('id="parent"'), 'Cross-reference inherited a display flag')
assert(inherited.include?('E. Editor (eds.)') && inherited.include?('Book'), 'Cross-reference metadata was lost')

rejects(fixture + '@article{later-year-first,title={Duplicate}}', 'Duplicate citation keys')
rejects('@article{broken,title={Unclosed}', 'parse')
rejects('@article{missing,author={A. Author},year={2026},journal={Journal}}', 'missing title')
rejects('@article{bad,author={A. Author},title={Title},year={future},journal={Journal}}', 'four-digit year')
rejects('@article{bad,author={A. Author},title={Title},year=2026,journal={Journal},url={javascript:alert(1)}}', 'Unsupported link URL')

Dir.mktmpdir do |dir|
  input = File.join(dir, 'publications.bib')
  output = File.join(dir, 'publications.html')
  File.write(input, fixture)
  Publications.write(input, output)
  before = File.read(output)
  File.write(input, '@article{broken,title={Unclosed}')
  begin
    Publications.write(input, output)
  rescue Publications::Invalid
    # A bad edit must not replace the last successful preview.
  end
  assert(File.read(output) == before, 'A failed build overwrote the last good output')
end

puts 'Publication conversion regression checks passed.'
