# frozen_string_literal: true

module HelixTui
  # Pure terminal escape-sequence decoder mirroring `node/src/keys.mjs`.
  module Keys
    SEQUENCES = [
      ["\e[A", { type: "up" }],
      ["\e[B", { type: "down" }],
      ["\e[C", { type: "right" }],
      ["\e[D", { type: "left" }],
      ["\e[5~", { type: "pageup" }],
      ["\e[6~", { type: "pagedown" }],
      ["\e[H", { type: "home" }],
      ["\e[F", { type: "end" }],
      ["\e[1~", { type: "home" }],
      ["\e[4~", { type: "end" }],
      ["\e[3~", { type: "delete" }],
      ["\eOA", { type: "up" }],
      ["\eOB", { type: "down" }],
      ["\eOC", { type: "right" }],
      ["\eOD", { type: "left" }],
    ].freeze

    SIMPLE = {
      "\r" => { type: "enter" },
      "\n" => { type: "enter" },
      "\t" => { type: "tab" },
      "\x7f" => { type: "backspace" },
      "\b" => { type: "backspace" },
      "\x03" => { type: "ctrl-c" },
      "\x04" => { type: "ctrl-c" },
    }.freeze

    module_function

    def decode_keys(buffer, final: false)
      events = []
      rest = buffer.to_s.dup

      until rest.empty?
        hit = SEQUENCES.find { |seq, _| rest.start_with?(seq) }
        if hit
          events << hit[1].dup
          rest = rest[hit[0].length..]
          next
        end

        ch = rest[0]
        if ch == "\e"
          is_prefix = SEQUENCES.any? { |seq, _| seq.start_with?(rest) }
          break if is_prefix && !final

          events << { type: "escape" }
          rest = rest[1..]
          next
        end

        if SIMPLE.key?(ch)
          events << SIMPLE[ch].dup
        elsif ch.ord >= 32
          events << { type: "char", value: ch }
        end
        rest = rest[1..]
      end

      [events, rest]
    end
  end
end
