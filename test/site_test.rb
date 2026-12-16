require 'bibtex'
require 'cgi'
require 'json'
require 'yaml'

root = File.expand_path('..', __dir__)
output = File.expand_path(ARGV.fetch(0, '_site'))
home = File.read(File.join(output, 'index.html'))
papers = File.read(File.join(output, 'publications/index.html'))
data = Dir[File.join(root, '_data/*.yml')].to_h { |path| [File.basename(path, '.yml'), YAML.safe_load_file(path)] }
profile = data.fetch('profile')

def check(condition, message)
  raise message unless condition
end

check(!File.exist?(File.join(output, 'scripts')), 'Local tools should not be in the published site')
check(!home.match?(/google-scholar-stats|gs_data\.json|total_cit/), 'Unexpected Scholar statistics in home page')
check(!File.exist?(File.join(output, 'google_scholar_crawler')), 'Old crawler should not ship')

# Check the actual Liquid output, including the data shared with search engines.
[home, papers].each do |html|
  person = JSON.parse(html[%r{<script type="application/ld\+json">(.*?)</script>}m, 1])
  check(person['@type'] == 'Person' && person['name'] == profile['name'], 'Incorrect Person name')
  check(person['jobTitle'] == profile['position'], 'Stale position in structured data')
  check(person['affiliation']['name'] == profile['affiliation']['name'], 'Stale affiliation')
  check(person['image'] == html[/property="og:image" content="([^"]+)"/, 1], 'Sharing image mismatch')
  check((Array(profile['alternate_names']) - person['alternateName']).empty?, 'Missing Person name variants')
  keywords = CGI.unescapeHTML(html[/name="keywords" content="([^"]+)"/, 1]).split(', ')
  short = profile['affiliation']['short'].downcase
  expected = [profile['name'], *profile['alternate_names'], short]
  expected += [profile['name'], profile['name'].split.reverse.join].map { |n| "#{n.delete(' ')} #{short}".downcase }
  check((expected - keywords).empty?, 'Missing SEO keywords')
  profile.fetch('links', {}).each_value do |link|
    check(html.scan(%(href="#{CGI.escapeHTML(link['url'])}")).size >= 2, "Missing link: #{link['label']}")
    check(person['sameAs'].include?(link['url']), 'Missing profile link in Person')
  end
  html.scan(/<img [^>]*src="([^"]+)"/).flatten.each do |url|
    next unless url.start_with?('/')
    # Ignore the deployment base path when checking files on disk.
    asset = url[%r{/(?:images|assets)/.+}]
    check(asset && File.file?(File.join(output, asset)), "Missing image: #{url}")
  end
end

data['navigation']['main'].each do |item|
  next unless item['component']
  id = item['url'].split('#')[1]
  check(home.scan(%(id="#{id}")).length == 1, "Bad navigation target: #{id}") if id
end
components = data['navigation']['main'].filter_map { |row| row['component'] }
%w[news fundings].each do |section|
  data[section].each do |row|
    check(row['date'].is_a?(String) && row['date'].match?(/\A\d{4}\.(0[1-9]|1[0-2])\z/), "Quote YYYY.MM in #{section}.yml")
    next unless components.include?(section)

    check(!row.fetch('text').empty? && home.include?("<em>#{row['date']}</em>"), "Missing #{section} row")
  end
end
if components.include?('education')
  data['education'].each do |school|
    check(CGI.unescapeHTML(home).include?(school.fetch('degree')), 'Missing education')
  end
end
students = components.include?('students') ? data['students'].size : 0
check(home.scan('class="student-item"').size == students, 'Student list mismatch')
bib = BibTeX.open(File.join(root, '_bibliography/papers.bib'))
selected = bib.entries.values.select { |entry| entry[:selected].to_s == 'true' }.map(&:key)
selected = [] unless components.include?('highlights')
check(papers.scan(/data-key="([^"]+)"/).flatten.sort == bib.entries.keys.sort, 'Publication list mismatch')
check(home.scan(/data-key="([^"]+)"/).flatten.sort == selected.sort, 'Highlights mismatch')
check(papers.scan('class="pub-btn pub-abs-btn"').size == bib.entries.values.count { |entry| entry.field?(:abstract) }, 'Missing abstract button')
puts 'Rendered pages passed (profile, SEO, navigation, images, sections and bibliography).'
