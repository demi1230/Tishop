class Cart < ApplicationRecord
  belongs_to :user, optional: true
  has_many :cart_items, dependent: :destroy
  has_many :product_variants, through: :cart_items

  validates :status, presence: true, inclusion: { in: %w[active converted] }
  validates :session_id, presence: true, if: -> { user_id.blank? }

  def total_price
    cart_items.sum { |item| item.product_variant.current_price * item.quantity }
  end

  def total_items
    cart_items.sum(:quantity)
  end
end
