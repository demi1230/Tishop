# TiShop - E-Commerce Internship Project

A small but realistic e-commerce web application built with Ruby on Rails, following best practices and conventions. This project demonstrates a production-ready structure suitable for internship portfolios.

## Stack

- **Ruby on Rails** 8.1.2 (latest stable)
- **ERB Views** (server-rendered, NOT SPA)
- **Tailwind CSS** (utility-first styling)
- **Stimulus** (Hotwire JavaScript framework)
- **SQLite** (development database)
- **bcrypt** (password hashing)

## Features

### Admin Features (CRUD)
- ✅ Categories management (with parent/child relationships)
- ✅ Brands management
- ✅ Products management with nested variants
- ✅ Product specifications linked to category attributes

### User Features
- ✅ Product browsing with search and filtering
- ✅ Shopping cart (guest & authenticated users)
- ✅ Order placement with shipping address
- ✅ Real-time cart updates via Stimulus

### Technical Highlights
- ✅ RESTful routing with logical nesting
- ✅ Hybrid HTML + JSON responses (ERB primary, JSON for AJAX)
- ✅ Stimulus controllers for interactivity
- ✅ Proper ActiveRecord associations and validations
- ✅ Foreign key constraints and database indexes
- ✅ Guest cart support via session

## Database Schema

The application follows the ERD strictly:

```
USER (has_one CART, has_many ORDERS)
CART (has_many CART_ITEMS) → supports guest users via session_id
CATEGORY (self-referencing parent/child, has_many CATEGORY_ATTRIBUTES)
BRAND (has_many PRODUCTS)
PRODUCT (belongs_to CATEGORY, belongs_to BRAND)
  ├── PRODUCT_SPECIFICATIONS (dynamic attributes via CATEGORY_ATTRIBUTES)
  └── PRODUCT_VARIANTS (SKU, pricing, inventory)
ORDER (belongs_to USER, has_one SHIPPING_ADDRESS)
  └── ORDER_ITEMS (snapshot of price_at_purchase)
```

## Setup

```bash
# Install dependencies
bundle install

# Setup database
bin/rails db:create db:migrate db:seed

# Start development server
bin/dev
```

Visit `http://localhost:3000`

## Seed Data

The seed file creates:
- 2 users (admin & customer)
- 4 brands (Apple, Samsung, Nike, Popflex)
- 6 categories (Electronics hierarchy, Apparel hierarchy)
- 5 products with 13 variants total
- Category attributes for dynamic specifications

**Login Credentials:**
- Admin: `admin@tishop.com` / `password123`
- Customer: `customer@example.com` / `password123`

## Routes Structure

```
root → products#index

# Admin CRUD
/categories
/brands
/products
/products/:id/variants (nested)

# User Flow
/cart (singular resource)
/cart_items (add/update/remove via JSON)
/orders (create from cart)
```

## Controller Architecture

### Admin Controllers (HTML-first with JSON support)
- **CategoriesController** - Manage product categories
- **BrandsController** - Manage brands
- **ProductsController** - CRUD with search/filter support
- **ProductVariantsController** - Nested under products

### User Flow Controllers
- **CartsController** - Show cart (find_or_create for guest/user)
- **CartItemsController** - Add/update/remove items (JSON responses for AJAX)
- **OrdersController** - Checkout flow, converts cart to order

### Why This Structure?

1. **Separation of Concerns**: Admin logic separate from user shopping flow
2. **RESTful Design**: Standard Rails conventions, easy to understand
3. **Hybrid Responses**: ERB for page loads, JSON for dynamic updates
4. **No Over-engineering**: No API namespace needed since we're not building a SPA

## ERB + JSON Coexistence

This application demonstrates the **Progressive Enhancement** pattern:

### ERB Views (Primary)
- Server-rendered HTML for SEO and initial page load
- Forms submit via standard HTTP POST
- Works without JavaScript

### JSON Endpoints (Enhancement)
- Same controllers respond to `.json` format
- Stimulus controllers fetch JSON for dynamic updates
- Cart operations use AJAX for smooth UX

**Example:**
```ruby
# ProductsController responds to both formats
def index
  @products = Product.all
  respond_to do |format|
    format.html  # renders ERB template
    format.json { render json: @products }  # for Stimulus fetch()
  end
end
```

### Benefits:
- ✅ Simple to maintain (single controller)
- ✅ Progressive enhancement (works without JS)
- ✅ Modern UX where needed (Stimulus interactions)
- ✅ No API versioning complexity

## Stimulus Controllers

### `product_list_controller.js`
- Real-time search and filtering
- Fetches JSON from `/products.json` with query params
- Updates table without page reload

### `product_form_controller.js`
- Modal open/close logic
- Dynamic variant field addition
- Form submission with error handling

### `cart_controller.js`
- Add items to cart via AJAX
- Update quantity with +/- buttons
- Real-time price calculations
- Cart badge updates

### Why Stimulus (Not React/Vue)?
- ✅ Rails-native, minimal JavaScript
- ✅ Progressive enhancement philosophy
- ✅ No build complexity
- ✅ Perfect for internship-level projects

## Models & Validations

All models include:
- ✅ Proper associations (`belongs_to`, `has_many`, etc.)
- ✅ Validations (presence, uniqueness, format)
- ✅ Custom methods for business logic
- ✅ Database constraints (foreign keys, indexes)

**Example - ProductVariant:**
```ruby
validates :sku, presence: true, uniqueness: true
validates :price, numericality: { greater_than: 0 }
validates :stock_quantity, numericality: { greater_than_or_equal_to: 0 }

def current_price
  sale_price.presence || price
end

def in_stock?
  stock_quantity > 0
end
```

## Migrations Order

Migrations follow **dependency order** to avoid foreign key errors:

1. Users, Brands (no dependencies)
2. Categories (self-referencing)
3. CategoryAttributes (depends on Categories)
4. Products (depends on Categories, Brands)
5. ProductSpecifications, ProductVariants (depend on Products)
6. Carts (depends on Users - optional)
7. CartItems (depends on Carts, ProductVariants)
8. Orders (depends on Users)
9. OrderItems, ShippingAddresses (depend on Orders)

## Internship-Level Best Practices

This project demonstrates:

### ✅ Rails Conventions
- RESTful routing
- Standard controller actions
- ActiveRecord associations
- Convention over configuration

### ✅ Code Organization
- Controllers separated by concern (admin vs user)
- Models have single responsibility
- Views use partials where appropriate
- Stimulus controllers focused and small

### ✅ Database Design
- Normalized schema
- Foreign key constraints
- Appropriate indexes
- Migration reversibility

### ✅ User Experience
- Flash messages for feedback
- Form validation with error display
- Responsive design (Tailwind) 
- Progressive enhancement

### ✅ NOT Over-Engineered
- No separate API app
- No authentication gem (simple has_secure_password)
- No payment gateway (out of scope)
- No complex state management

## What's Intentionally Missing

These features are **not included** as per requirements:

- ❌ Full authentication system (Devise) - simplified for demo
- ❌ Admin authorization (Pundit/CanCanCan) - TODO for production
- ❌ Payment processing - out of scope
- ❌ Image uploads - not in ERD
- ❌ Email notifications - not required
- ❌ API versioning - not needed (hybrid approach)

## Future Enhancements (Post-Internship)

If expanding this project:

1. Add proper authentication with Devise
2. Implement authorization (admin-only actions)
3. Add product images with ActiveStorage
4. Integrate payment gateway (Stripe)
5. Email confirmations with ActionMailer
6. Product reviews and ratings
7. Search with Elasticsearch/PgSearch
8. Analytics dashboard for admin

## Testing

This is a demonstration project. For production, add:

- Model tests (RSpec/Minitest)
- Controller tests
- System tests with Capybara
- Fixtures/Factories

## Deployment Considerations

For production:

1. Switch to PostgreSQL (SQLite is dev only)
2. Add environment variable management (dotenv)
3. Configure asset pipeline for production
4. Set up monitoring (Sentry, etc.)
5. Add HTTPS and security headers
6. Implement proper session management

## Learning Outcomes

This project demonstrates understanding of:

- MVC architecture
- RESTful API design
- Database relationships and migrations
- Modern Rails patterns (Hotwire/Stimulus)
- Progressive enhancement
- E-commerce domain modeling
- Clean code organization

---

**Created as an internship portfolio project - January 2026**

Things you may want to cover:

* Ruby version

* System dependencies

* Configuration

* Database creation

* Database initialization

* How to run the test suite

* Services (job queues, cache servers, search engines, etc.)

* Deployment instructions

* ...
