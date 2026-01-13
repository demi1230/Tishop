class Order < ApplicationRecord
  belongs_to :user
  has_many :order_items, dependent: :destroy
  has_one :shipping_address, dependent: :destroy

  validates :total_price, presence: true, numericality: { greater_than: 0 }
  validates :status, presence: true, inclusion: { in: %w[pending paid shipped delivered cancelled] }

  accepts_nested_attributes_for :shipping_address
  accepts_nested_attributes_for :order_items

  def self.create_from_cart(cart, user, shipping_address_params)
    transaction do
      order = user.orders.create!(
        total_price: cart.total_price,
        status: "pending"
      )

      cart.cart_items.each do |cart_item|
        order.order_items.create!(
          product_variant: cart_item.product_variant,
          quantity: cart_item.quantity,
          price_at_purchase: cart_item.product_variant.current_price
        )
      end

      order.create_shipping_address!(shipping_address_params)
      
      cart.update!(status: "converted")
      cart.cart_items.destroy_all

      order
    end
  end
end
