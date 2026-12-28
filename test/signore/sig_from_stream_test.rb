require 'stringio'
require_relative '../test_helper'
require_relative '../../lib/signore/sig_from_stream'

module Signore
  describe SigFromStream do
    describe '.call' do
      it 'asks about signature parts' do
        io = capture_io { SigFromStream.call StringIO.new("\n\n\n\n\n") }

        _(io.first).must_equal <<~end

          text?

          author?

          subject?

          source?
        end
      end

      it 'asks about signature parts and returns resulting signature' do
        input = StringIO.new <<~end
          You do have to be mad to work here, but it doesn’t help.

          Gary Barnes

          asr
        end
        sig = nil
        capture_io { sig = SigFromStream.call input }
        text = 'You do have to be mad to work here, but it doesn’t help.'

        _(sig).must_equal Signature.new(author: 'Gary Barnes', source: 'asr',
                                        text: text)
      end

      it 'handles multi-line signatures' do
        input = StringIO.new <<~end
          ‘You’ve got an interesting accent. Subtle. I can’t place it.’
          ‘It’s text-to-speech… I was raised by smartphones.’

          Patrick Ewing


        end
        sig = nil
        capture_io { sig = SigFromStream.call input }
        text = <<~end.strip
          ‘You’ve got an interesting accent. Subtle. I can’t place it.’
          ‘It’s text-to-speech… I was raised by smartphones.’
        end
        _(sig).must_equal Signature.new(author: 'Patrick Ewing', text: text)
      end

      it 'replaces apostrophes and quotation marks with typographic ones' do
        sng = nil
        dbl = nil
        single = "There's no 'i' in 'denial'."
        double = 'There"s no "i" in "denial".'
        author = "\n\nʎoɟ ʎɹoɔ\n\n\n"
        capture_io { sng = SigFromStream.call(StringIO.new(single + author)) }
        capture_io { dbl = SigFromStream.call(StringIO.new(double + author)) }
        text = 'There’s no ‘i’ in ‘denial’.'

        _(sng).must_equal Signature.new(author: author.strip, text:)
        _(dbl).must_equal Signature.new(author: author.strip, text:)
      end

      it 'replaces hyphens with en dashes' do
        stream = "355/113 - not π, but an incredible simulation.\n\n\n\n\n"
        sig = nil
        capture_io { sig = SigFromStream.call(StringIO.new(stream)) }
        text = '355/113 – not π, but an incredible simulation.'

        _(sig).must_equal Signature.new(text:)
      end

      it 'replaces double hyphens with em dashes' do
        stream = "word -- word\n\n\n\n\n"
        sig = nil
        capture_io { sig = SigFromStream.call(StringIO.new(stream)) }

        _(sig).must_equal Signature.new(text: 'word — word')
      end

      it 'treats quotes after digits as closing quotes' do
        stream = "5'6\" tall\n\n\n\n\n"
        sig = nil
        capture_io { sig = SigFromStream.call(StringIO.new(stream)) }

        _(sig).must_equal Signature.new(text: '5’6’ tall')
      end

      it 'treats a quote at the end of the text as a closing quote' do
        stream = "end with quote '\n\n\n\n\n"
        sig = nil
        capture_io { sig = SigFromStream.call(StringIO.new(stream)) }

        _(sig).must_equal Signature.new(text: 'end with quote ’')
      end
    end
  end
end
