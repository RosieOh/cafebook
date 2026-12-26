class ApplicationRecord < ActiveRecord::Base
  primary_abstract_class

  # enum 값의 화면용 이름. 예) Memo.enum_label(:status, "done") => "처리함"
  def self.enum_label(name, value)
    I18n.t("activerecord.enums.#{model_name.i18n_key}.#{name}.#{value}")
  end
end
