# Rails는 barista를 data처럼 이미 복수인 말로 본다. 단수와 복수를 직접 알려 준다
ActiveSupport::Inflector.inflections(:en) do |inflect|
  inflect.irregular "barista", "baristas"
end
