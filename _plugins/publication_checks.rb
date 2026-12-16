require 'bibtex'

module PublicationChecks
  def self.parse(source, root)
    # bibtex-ruby silently renames duplicate keys and normally discards stray text.
    lexer = BibTeX::Lexer.new(include: [:errors, :meta_content])
    lexer.analyse(source)
    keys = {}
    lexer.stack.each do |type, value|
      case type
      when :KEY
        raise ArgumentError, "Duplicate BibTeX key: #{value}" if keys[value]
        keys[value] = true
      when :META_CONTENT
        stray = value.lines.find { |line| !line.strip.empty? && !line.lstrip.start_with?('%') }
        raise ArgumentError, "Outside BibTeX entry after #{keys.keys.last}: #{stray.strip[0, 80]}" if stray
      end
    end

    library = BibTeX.parse(source)
    raise ArgumentError, "Invalid BibTeX: #{library.errors.first}" unless library.errors.empty?
    dois = {}
    library.entries.each_value do |paper|
      %i[title author year].each do |field|
        raise ArgumentError, "#{paper.key}: missing #{field}" if paper[field].to_s.strip.empty?
      end
      doi = paper[:doi].to_s.strip.downcase
      unless doi.empty?
        raise ArgumentError, "#{paper.key}: same DOI as #{dois[doi]}" if dois[doi]
        dois[doi] = paper.key
      end
      preview = paper[:preview].to_s
      next if preview.empty? || preview.match?(%r{\Ahttps?://})

      unless File.file?(File.join(root, preview))
        raise ArgumentError, "#{paper.key}: missing preview #{preview}"
      end
    end
    library
  end
end

if defined?(Jekyll::Hooks)
  Jekyll::Hooks.register :site, :post_read do |site|
    PublicationChecks.parse(File.read(site.in_source_dir('_bibliography/papers.bib')), site.source)
  end
end
