class CartItem < ApplicationRecord
  belongs_to :cart
  belongs_to :product_variant

  validates :quantity, presence: true, numericality: { greater_than: 0 }
  validate :stock_available

  def subtotal
    product_variant.current_price * quantity
  end

  private

  def stock_available
    if quantity && product_variant && quantity > product_variant.stock_quantity
      errors.add(:quantity, "exceeds available stock (#{product_variant.stock_quantity})")
    end
  end
end
