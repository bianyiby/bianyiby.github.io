# Use the same identity for Jekyll Feed, the site layouts and structured data.
Jekyll::Hooks.register :site, :post_read do |site|
  profile = site.data.fetch('profile')
  org = profile.fetch('affiliation')
  name = profile.fetch('name')
  title = profile['name_zh'] ? "#{name} (#{profile['name_zh']})" : name
  site.config['title'] = title
  site.config['description'] = profile['description']

  aliases = [profile['name_zh'], *profile['alternate_names']].compact
  topics = Array(profile['topics'])
  short = org.fetch('short')
  role = profile.fetch('position')
  keywords = [name, *aliases, short, short.downcase, role.downcase, org['url']]
  keywords += [name, name.split.reverse.join].map { |n| "#{n.delete(' ')} #{short}".downcase }
  site.config['keywords'] = (keywords + topics.map(&:downcase) + Array(profile['extra_keywords'])).compact.uniq.join(', ')
  site.config['seo_description'] = "#{title} - #{role} at #{short}. Research on #{topics.join(', ').downcase}."
  site.config['person'] = {
    '@context' => 'https://schema.org', '@type' => 'Person',
    'name' => name, 'alternateName' => aliases, 'jobTitle' => role,
    'affiliation' => {
      '@type' => 'Organization', 'name' => org.fetch('name'),
      'alternateName' => [*org['alternate_names'], short]
    },
    'email' => ("mailto:#{profile['email']}" if profile['email']),
    'url' => site.config['url'].to_s + site.config['baseurl'].to_s,
    'image' => site.config['url'].to_s + site.config['baseurl'].to_s + profile.fetch('avatar'),
    'sameAs' => [*profile.fetch('links', {}).values.map { |link| link['url'] }, org['url'], org['url_en']].compact,
    'knowsAbout' => topics
  }.compact
end
