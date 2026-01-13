# Clear existing data
puts "Clearing existing data..."
[OrderItem, ShippingAddress, Order, CartItem, Cart, ProductVariant, ProductSpecification, Product, CategoryAttribute, Category, Brand, User].each(&:destroy_all)

# Create Users
puts "Creating users..."
admin = User.create!(
  email: "admin@tishop.com",
  first_name: "Admin",
  last_name: "User",
  password: "password123",
  role: "admin"
)

customer = User.create!(
  email: "customer@example.com",
  first_name: "John",
  last_name: "Doe",
  password: "password123",
  role: "customer"
)

# Create Brands
puts "Creating brands..."
apple = Brand.create!(name: "Apple", website_url: "https://apple.com")
samsung = Brand.create!(name: "Samsung", website_url: "https://samsung.com")
nike = Brand.create!(name: "Nike", website_url: "https://nike.com")
popflex = Brand.create!(name: "Popflex", website_url: "https://popflex.com")

# Create Categories
puts "Creating categories..."
electronics = Category.create!(name: "Electronics")
phones = Category.create!(name: "Smartphones", parent: electronics)
laptops = Category.create!(name: "Laptops", parent: electronics)

apparel = Category.create!(name: "Apparel")
womens = Category.create!(name: "Women's Clothing", parent: apparel)
mens = Category.create!(name: "Men's Clothing", parent: apparel)

# Create Category Attributes
puts "Creating category attributes..."
ram_attr = CategoryAttribute.create!(
  category: laptops,
  name: "RAM",
  unit: "GB",
  is_required: true
)

storage_attr = CategoryAttribute.create!(
  category: laptops,
  name: "Storage",
  unit: "GB",
  is_required: true
)

material_attr = CategoryAttribute.create!(
  category: womens,
  name: "Material",
  unit: nil,
  is_required: true
)

# Create Products with Variants
puts "Creating products..."

# iPhone Product
iphone = Product.create!(
  name: "iPhone 15 Pro",
  description: "The latest flagship smartphone from Apple with advanced features",
  category: phones,
  brand: apple
)

iphone.product_variants.create!([
  { sku: "IPHONE15-BLK-128", name: "Black / 128GB", price: 999.99, stock_quantity: 50 },
  { sku: "IPHONE15-BLK-256", name: "Black / 256GB", price: 1099.99, stock_quantity: 30 },
  { sku: "IPHONE15-WHT-128", name: "White / 128GB", price: 999.99, sale_price: 899.99, stock_quantity: 25 }
])

# MacBook Product
macbook = Product.create!(
  name: "MacBook Pro 14",
  description: "Powerful laptop for professionals",
  category: laptops,
  brand: apple
)

macbook_variant = macbook.product_variants.create!([
  { sku: "MBP14-M3-16-512", name: "M3 / 16GB / 512GB", price: 1999.99, stock_quantity: 15 },
  { sku: "MBP14-M3-32-1TB", name: "M3 / 32GB / 1TB", price: 2499.99, stock_quantity: 10 }
])

# Add specifications
macbook.product_specifications.create!([
  { category_attribute: ram_attr, value: "16GB" },
  { category_attribute: storage_attr, value: "512GB" }
])

# Samsung Galaxy
galaxy = Product.create!(
  name: "Galaxy S24 Ultra",
  description: "Samsung's flagship smartphone with S Pen",
  category: phones,
  brand: samsung
)

galaxy.product_variants.create!([
  { sku: "S24U-GRY-256", name: "Gray / 256GB", price: 1199.99, stock_quantity: 40 },
  { sku: "S24U-BLK-512", name: "Black / 512GB", price: 1399.99, sale_price: 1299.99, stock_quantity: 20 }
])

# Nike Shoes
shoes = Product.create!(
  name: "Nike Air Max",
  description: "Comfortable running shoes",
  category: mens,
  brand: nike
)

shoes.product_variants.create!([
  { sku: "AIRMAX-BLK-10", name: "Black / Size 10", price: 129.99, stock_quantity: 100 },
  { sku: "AIRMAX-BLK-11", name: "Black / Size 11", price: 129.99, stock_quantity: 80 },
  { sku: "AIRMAX-WHT-10", name: "White / Size 10", price: 129.99, sale_price: 99.99, stock_quantity: 60 }
])

# Popflex Activewear
activewear = Product.create!(
  name: "Popflex Sports Leggings",
  description: "High-quality workout leggings",
  category: womens,
  brand: popflex
)

activewear.product_variants.create!([
  { sku: "PFLEX-BLK-S", name: "Black / Small", price: 49.99, stock_quantity: 150 },
  { sku: "PFLEX-BLK-M", name: "Black / Medium", price: 49.99, stock_quantity: 200 },
  { sku: "PFLEX-BLU-M", name: "Blue / Medium", price: 49.99, sale_price: 39.99, stock_quantity: 100 }
])

activewear.product_specifications.create!(
  category_attribute: material_attr,
  value: "85% Polyester, 15% Spandex"
)

puts "Seeding completed!"
puts "Users: #{User.count}"
puts "Brands: #{Brand.count}"
puts "Categories: #{Category.count}"
puts "Products: #{Product.count}"
puts "Product Variants: #{ProductVariant.count}"
puts ""
puts "Login credentials:"
puts "Admin: admin@tishop.com / password123"
puts "Customer: customer@example.com / password123"
