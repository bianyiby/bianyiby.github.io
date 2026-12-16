require 'base64'
require 'cgi'

# A missing photo needs no generated file, Python dependency or extra build step.
Jekyll::Hooks.register :site, :post_read do |site|
  colors = %w[#4a90d9 #e67e22 #27ae60 #8e44ad #c0392b #16a085 #d35400 #2980b9 #f39c12 #7f8c8d #2c3e50 #e84393]
  Array(site.data['students']).each_with_index do |student, index|
    photo = student['photo'].to_s
    path = "/images/students/#{photo}"
    if !photo.empty? && File.file?(site.in_source_dir(path))
      student['photo_url'] = path
      next
    end

    surname = student.fetch('name').split('(').first.split.last
    letter = CGI.escapeHTML(surname[0].upcase)
    svg = <<~SVG
      <svg xmlns="http://www.w3.org/2000/svg" width="200" height="200">
        <rect width="200" height="200" fill="#{colors[index % colors.size]}"/>
        <text x="100" y="100" dy=".35em" text-anchor="middle" fill="white"
              font-family="sans-serif" font-weight="bold" font-size="100">#{letter}</text>
      </svg>
    SVG
    student['photo_url'] = "data:image/svg+xml;base64,#{Base64.strict_encode64(svg)}"
  end
end
