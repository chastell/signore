require_relative 'signature'
require_relative 'tags'

module Signore
  class SigFromStream
    def self.call(input, tags: Tags.new) = new(input, tags:).call

    def initialize(input, tags: Tags.new)
      @input = input
      @tags  = tags
    end

    def call
      Signature.new(author: params.author, source: params.source,
                    subject: params.subject, tags: tags.required,
                    text: params.text)
    end

    Params = Struct.new(:text, :author, :subject, :source)

    private

    attr_reader :input, :tags

    def get_param(param)
      puts "\n#{param}?"
      separator = param == :text ? "\n\n" : "\n"
      typographize(input.gets(separator).strip)
    end

    # Turn straight quotes and dashes into typographic ones, based on
    # the position of each quote: a quote opening a word (preceded by
    # whitespace or opening punctuation and followed by a letter or
    # digit) becomes ‘, any other quote becomes ’. A spaced hyphen
    # becomes an en dash and a double hyphen an em dash.
    def typographize(text)
      result = +''
      text.each_char.with_index do |char, index|
        if char == "'" || char == '"'
          prev = index.zero? ? nil : text[index - 1]
          nxt = text[index + 1]
          opening = (prev.nil? || prev.match?(/[\s(\[{<—–]/)) &&
                    !nxt.nil? && nxt.match?(/[\p{L}\p{N}]/)
          result << (opening ? '‘' : '’')
        else
          result << char
        end
      end
      result.gsub(' - ', ' – ').gsub(/--/, '—')
    end

    def params
      @params ||= Params.new(*Params.members.map(&method(:get_param)))
    end
  end
end
