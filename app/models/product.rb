class Product < ApplicationRecord
  belongs_to :category
  belongs_to :brand

  has_many :product_specifications, dependent: :destroy
  has_many :product_variants, dependent: :destroy
  has_many :category_attributes, through: :product_specifications

  validates :name, presence: true
  validates :description, presence: true

  accepts_nested_attributes_for :product_variants, allow_destroy: true
  accepts_nested_attributes_for :product_specifications, allow_destroy: true
end
