# frozen_string_literal: true

require_relative "lib/diff_l_c_s/version"

Gem::Specification.new do |spec|
  spec.name = "difflcs"
  spec.version = DiffLCS::VERSION
  spec.authors = ["Wybo Wiersma"]
  spec.email = ["mail@wybowiersma.net"]

  spec.summary = "Diff algorithm that can detect text that has moved"
  spec.description = "A reasonably fast diff algorithm using longest common substrings that " \
                     "can also detect text that has moved"
  spec.homepage = "https://github.com/wybo/difflcs"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.4"

  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/master/CHANGELOG"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir["lib/**/*.rb", "CHANGELOG", "LICENSE", "README.md"]
  spec.require_paths = ["lib"]

  spec.add_dependency "positionrange", ">= 0.8"
end
