# frozen_string_literal: true

class Example
  hash_branch('widgets') do |r|
    r.is do
      r.get do
        @records = Widget.all
        view('widgets/index')
      end
    end

    r.is Integer do |id|
      r.get do
        @record = Widget[id] or r.halt(404)
        view('widgets/show')
      end
    end
  end
end
