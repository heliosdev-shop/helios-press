require_relative "lib/helios/press/version"

Gem::Specification.new do |spec|
  spec.name        = "helios-press"
  spec.version     = Helios::Press::VERSION
  spec.authors     = [ "Jason Fleetwood-Boldt" ]
  spec.email       = [ "jason@heliosflow.ai" ]
  spec.homepage    = "https://github.com/heliosdev-shop/helios-press"
  spec.summary     = "Multi-block blog post editor for Rails with drag-to-reorder"
  spec.description = "A Rails engine providing a WordPress-like block editor for blog posts. Supports text (ActionText), image stacks, and video blocks with drag-to-reorder."
  spec.license     = "Nonstandard"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    Dir["{app,config,db,lib}/**/*", "MIT-LICENSE", "Rakefile", "README.md"]
  end

  spec.add_dependency "rails", ">= 8.0"
  spec.add_dependency "acts_as_list", ">= 1.0"
  spec.add_dependency "nokogiri", ">= 1.13"
  spec.add_dependency "helios-videos"
  spec.add_dependency "helios-sitemap"
  spec.add_dependency "helios-seo"
end
