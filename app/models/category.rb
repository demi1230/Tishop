class Category < ApplicationRecord
  belongs_to :parent, class_name: "Category", optional: true
  has_many :children, class_name: "Category", foreign_key: :parent_id, dependent: :destroy

  has_many :products, dependent: :destroy
  has_many :category_attributes, dependent: :destroy

  validates :name, presence: true

  scope :root_categories, -> { where(parent_id: nil) }
end
