class Brand < ApplicationRecord
  has_many :products, dependent: :destroy

  validates :name, presence: true, uniqueness: true
  validates :website_url, format: { with: URI::DEFAULT_PARSER.make_regexp, allow_blank: true }
end
