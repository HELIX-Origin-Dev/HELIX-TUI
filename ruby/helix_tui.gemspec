# frozen_string_literal: true

Gem::Specification.new do |spec|
  spec.name          = "helix_tui_core"
  spec.version       = "0.2.0"
  spec.authors       = ["HELIX Origin"]
  spec.summary       = "HELIX TUI Core — dynamic, layout-agnostic terminal UI engine for Ruby."
  spec.description   = "Provides ANSI/Unicode framing, progress bars, spinners, and key decoding for Ruby shell TUI scripts."
  spec.homepage      = "https://github.com/HELIX-Origin-Dev/HELIX-TUI"
  spec.license       = "MIT"
  spec.files         = Dir["lib/**/*.rb", "README.md", "LICENSE"]
  spec.require_paths = ["lib"]
  spec.required_ruby_version = ">= 3.1"
  spec.metadata["github_repo"] = "ssh://github.com/HELIX-Origin-Dev/HELIX-TUI"
end
