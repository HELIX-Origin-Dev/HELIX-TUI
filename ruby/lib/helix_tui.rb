# frozen_string_literal: true

# Reusable HELIX three-pane terminal UI engine primitives for Ruby.
module HelixTui
  VERSION = "0.2.0"
  ANSI_RE = /\e\[[0-9;?]*[ -\/]*[@-~]/

  module Theme
    module_function

    def strip_ansi(text)
      text.to_s.gsub(ANSI_RE, "")
    end

    def fit(text, width)
      target = [0, width.to_i].max
      clean = strip_ansi(text)
      return clean if clean.length == target
      return clean + (" " * (target - clean.length)) if clean.length < target
      target > 1 ? "#{clean[0, target - 1]}…" : clean[0, target]
    end

    def wrap_text(text, width)
      max_w = [1, width.to_i].max
      words = strip_ansi(text).strip.split(/\s+/)
      return [] if words.empty?

      lines = []
      current = +""
      words.each do |word|
        if current.empty?
          current = word.dup
        elsif current.length + 1 + word.length <= max_w
          current << " " << word
        else
          lines << current
          current = word.dup
        end
      end
      lines << current unless current.empty?
      lines
    end
  end

  module Progress
    SPINNER_FRAMES = ["|", "/", "-", "\\"].freeze
    PERCENT_RE = /(\d{1,3}(?:\.\d+)?)\s*%/
    STEP_RE = /^(Compiling|Checking|Finished|Bundling|Building|Running)\s+(.{1,48})/
    FRAME_BAR_RE = /^\s*[\[(]?[█░▓▒#=-]{4,}[\])]?/

    module_function

    def clamp_percent(value)
      num = value.to_f
      return 0.0 unless num.finite?
      [[num, 0.0].max, 100.0].min
    end

    def spinner_frame(tick = 0, frames = SPINNER_FRAMES)
      list = frames && !frames.empty? ? frames : SPINNER_FRAMES
      list[tick.to_i.abs % list.length]
    end

    def format_elapsed(ms)
      total = [0, (ms.to_i / 1000)].max
      h = total / 3600
      m = (total % 3600) / 60
      s = total % 60
      h.positive? ? format("%d:%02d:%02d", h, m, s) : format("%02d:%02d", m, s)
    end

    def render_progress_bar(percent: nil, width: 20, tick: 0, fill_char: "#", empty_char: "-")
      bar_w = [6, width.to_i].max
      if !percent.nil? && percent.to_f.finite?
        pct = clamp_percent(percent).round
        filled = ((pct / 100.0) * bar_w).round
        return format("[%s%s] %3d%%", fill_char * filled, empty_char * (bar_w - filled), pct)
      end

      block_w = [2, bar_w / 4].max
      span = [1, bar_w - block_w].max
      cycle = span * 2
      raw = tick.to_i.abs % cycle
      pos = raw <= span ? raw : cycle - raw
      track = (empty_char * pos) + (fill_char * block_w) + (empty_char * [0, bar_w - pos - block_w].max)
      "[#{track}] #{spinner_frame(tick)}"
    end

    def parse_progress_hint(raw_line)
      clean = Theme.strip_ansi(raw_line).strip
      return { percent: nil, step: "", progress_only: false } if clean.empty?

      pm = clean.match(PERCENT_RE)
      percent = pm && pm[1].to_f.between?(0, 100) ? pm[1].to_f : nil
      sm = clean.match(STEP_RE)
      step = if sm
               "#{sm[1]} #{sm[2]}".strip
             elsif clean.include?("Building with Tauri")
               "Building with Tauri (compiling + bundling)"
             else
               ""
             end
      progress_only = FRAME_BAR_RE.match?(clean) && clean.include?("Building with Tauri")
      { percent: percent, step: step, progress_only: progress_only }
    end
  end
end

require_relative "helix_tui/keys"
