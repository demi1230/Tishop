class ShippingAddress < ApplicationRecord
  belongs_to :order

  validates :city, presence: true
  validates :district, presence: true
  validates :apartment_details, presence: true
  validates :phone_number, presence: true, format: { with: /\A[0-9\-\+\s\(\)]+\z/ }

  def full_address
    "#{apartment_details}, #{district}, #{city}"
  end
end
