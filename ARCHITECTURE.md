# TiShop Architecture Documentation

## Why This Controller Structure?

### 1. Separation of Admin vs User Concerns

**Admin Controllers** (Categories, Brands, Products, ProductVariants):
- Focus: CRUD operations for managing catalog
- Security: Should have authentication/authorization (TODO)
- Views: Admin-focused UI (tables, forms)
- Response: Primarily HTML, JSON for convenience

**User Flow Controllers** (Carts, CartItems, Orders):
- Focus: Shopping experience
- Security: Session-based (guest support)
- Views: Customer-focused UI (shopping cart, checkout)
- Response: Mix of HTML (pages) and JSON (dynamic updates)

**Benefits:**
- ✅ Single Responsibility Principle - each controller has one job
- ✅ Easy to add admin authentication later
- ✅ Clear separation makes onboarding easier
- ✅ Testability - can mock admin vs user contexts separately

### 2. RESTful Design Without Namespace

**Why no `/api` namespace?**

This is a **traditional Rails app with progressive enhancement**, not a decoupled API:

```ruby
# ❌ NOT doing this:
namespace :api do
  namespace :v1 do
    resources :products
  end
end

# ✅ Instead doing this:
resources :products do
  respond_to :html, :json
end
```

**Reasoning:**
- Primary interface is HTML (ERB views)
- JSON responses are for Stimulus AJAX calls, not external API consumers
- No versioning needed (internal use only)
- Simpler route structure
- No CORS complexity
- Perfect for internship-level projects

**When you WOULD use API namespace:**
- Mobile app consuming your API
- Third-party integrations
- SPA frontend (React, Vue)
- Public API for developers

### 3. Nested Resources

```ruby
resources :products do
  resources :product_variants, path: 'variants'
end
```

**Why nest ProductVariants under Products?**
- ✅ Variants don't exist without a product (strong ownership)
- ✅ URLs are semantic: `/products/123/variants/456`
- ✅ Automatic scoping: `@product.product_variants.find(params[:id])`
- ✅ RESTful best practice for parent-child relationships

**Why NOT nest everything?**
- Categories, Brands are top-level resources (no parent)
- Carts/Orders belong to users but managed independently
- Avoid deep nesting (max 1 level deep is Rails convention)

---

## How ERB + JSON Coexist

### The Hybrid Pattern

This app uses **Progressive Enhancement**:

```
┌─────────────────────────────────────┐
│         Browser Request             │
└──────────────┬──────────────────────┘
               │
        Does it have .json?
               │
       ┌───────┴────────┐
       │                │
      YES              NO
       │                │
   Return JSON     Render ERB
   (for AJAX)      (full page)
```

### Example: Products Controller

```ruby
def index
  @products = Product.all
  
  # Filtering (works for both HTML and JSON)
  @products = @products.where(category_id: params[:category_id]) if params[:category_id].present?
  
  respond_to do |format|
    format.html  # → renders app/views/products/index.html.erb
    format.json { render json: @products.as_json(include: [:category, :brand]) }
  end
end
```

### Usage Patterns

**1. Initial Page Load (ERB)**
```
User visits /products
  ↓
Rails renders index.html.erb
  ↓
Full HTML page with data
  ↓
Browser displays immediately (no JS needed)
```

**2. Dynamic Updates (JSON + Stimulus)**
```
User types in search box
  ↓
Stimulus controller catches input event
  ↓
fetch('/products.json?search=iphone')
  ↓
Server returns JSON
  ↓
Stimulus updates DOM without page reload
```

### Why This Approach?

**✅ Progressive Enhancement:**
- Works without JavaScript (accessibility)
- SEO-friendly (server-rendered HTML)
- Fast initial load
- Enhanced UX when JS available

**✅ Maintainability:**
- Single controller for both formats
- No code duplication
- Standard Rails conventions
- Easy for junior devs to understand

**✅ Performance:**
- HTML for first paint
- JSON for subsequent updates
- No full-page reloads needed
- Browser caching works naturally

**❌ When NOT to use:**
- Building a mobile app (use API-only mode)
- Complex SPA (use React/Vue + JSON API)
- Real-time requirements (use ActionCable)

---

## Internship-Level Patterns

### What Makes This "Internship-Ready"?

**1. Follows Rails Conventions**
```ruby
# ✅ Standard naming
class ProductsController < ApplicationController
  def index; end
  def show; end
  def new; end
  def create; end
  # etc...
end

# ❌ Non-standard (confusing)
class ProductsController < ApplicationController
  def list_all_products; end  # should be 'index'
  def product_details; end     # should be 'show'
end
```

**2. Proper Model Responsibilities**
```ruby
# ✅ Business logic in model
class Cart < ApplicationRecord
  def total_price
    cart_items.sum { |item| item.subtotal }
  end
end

# ❌ Logic in controller (wrong place)
class CartsController
  def show
    @total = 0
    @cart.cart_items.each { |item| @total += item.price * item.quantity }
  end
end
```

**3. DRY Controllers with Callbacks**
```ruby
class ProductsController < ApplicationController
  before_action :set_product, only: [:show, :edit, :update, :destroy]
  
  private
  
  def set_product
    @product = Product.find(params[:id])
  end
end
```

**4. Strong Parameters**
```ruby
def product_params
  params.require(:product).permit(
    :name, :description, :category_id, :brand_id,
    product_variants_attributes: [:id, :sku, :name, :price, :_destroy]
  )
end
```

**5. Validations at Model Level**
```ruby
class Product < ApplicationRecord
  validates :name, presence: true
  validates :category_id, presence: true
  validates :brand_id, presence: true
end
```

### Common Internship Mistakes AVOIDED

**❌ Fat Controllers:**
```ruby
# Bad: Too much logic in controller
def create
  @product = Product.new(product_params)
  @product.variants.each do |v|
    if v.price < 0
      v.errors.add(:price, "must be positive")
    end
  end
  # ... 50 more lines
end
```

**✅ Thin Controllers:**
```ruby
# Good: Logic in model, controller just coordinates
def create
  @product = Product.new(product_params)
  if @product.save
    redirect_to @product
  else
    render :new
  end
end
```

---

## Database Design Decisions

### 1. Why ProductVariant Instead of Options?

Some e-commerce platforms use `ProductOption` + `ProductOptionValue`:

```ruby
# Alternative approach (more complex):
Product
  has_many :options (Color, Size)
    has_many :option_values (Red, Blue, XL, L)
      → combinations create variants
```

**We chose simpler ProductVariant:**
```ruby
Product
  has_many :product_variants (already combined: "Blue / XL")
```

**Why?**
- ✅ Simpler for internship project
- ✅ Easier to understand
- ✅ Matches ERD specification
- ✅ Sufficient for most use cases
- ✅ Unique SKU per variant (real-world)

### 2. Why CategoryAttribute?

Allows **dynamic product specifications** without adding columns:

```ruby
# Electronics category:
CategoryAttribute.create!(category: electronics, name: "RAM", unit: "GB")
CategoryAttribute.create!(category: electronics, name: "Storage", unit: "TB")

# Apparel category:
CategoryAttribute.create!(category: apparel, name: "Material")
CategoryAttribute.create!(category: apparel, name: "Care Instructions")

# Product can have different specs based on category!
macbook.product_specifications.create!(
  category_attribute: ram_attribute,
  value: "16GB"
)
```

**Benefits:**
- ✅ No schema changes for new product types
- ✅ Each category has its own attributes
- ✅ Type-safe (through associations)
- ✅ Queryable and filterable

### 3. Why price_at_purchase in OrderItem?

```ruby
class OrderItem < ApplicationRecord
  belongs_to :product_variant
  # Stores price at time of order
  validates :price_at_purchase, presence: true
end
```

**Why not just reference ProductVariant.price?**

```ruby
# ❌ Problem if we did this:
order_item.total = order_item.product_variant.price * quantity

# If product price changes:
# - Historical orders show wrong totals
# - Accounting becomes impossible
# - Can't track revenue accurately
```

**Solution: Snapshot pricing**
```ruby
# ✅ At order time, copy the price:
order.order_items.create!(
  product_variant: variant,
  quantity: 2,
  price_at_purchase: variant.current_price  # frozen in time
)
```

### 4. Guest Cart Strategy

```ruby
class Cart < ApplicationRecord
  belongs_to :user, optional: true  # ← KEY: optional
  validates :session_id, presence: true, if: -> { user_id.blank? }
end

# In controller:
if current_user
  @cart = current_user.cart || current_user.create_cart!
else
  # Guest user - use session
  @cart = Cart.find_or_create_by!(session_id: session.id.to_s)
end
```

**Why this approach?**
- ✅ Guest checkout (no forced registration)
- ✅ Can convert guest cart to user cart later
- ✅ Simple session-based tracking
- ✅ No complex cookie management

---

## Stimulus Design Philosophy

### Why Stimulus Over React/Vue?

**Rails Philosophy:**
> "HTML over the wire" - Send HTML from server, enhance with minimal JS

**Stimulus fits this:**
```javascript
// Stimulus: Enhance existing HTML
export default class extends Controller {
  connect() {
    console.log("Enhancing existing DOM element")
  }
  
  updateQuantity() {
    // Update via AJAX, manipulate DOM
  }
}
```

**vs React:**
```javascript
// React: JS controls everything
function Cart() {
  const [items, setItems] = useState([])
  // Fetch data, manage state, render HTML
  return <div>...</div>
}
```

### Stimulus Controller Patterns

**1. Data Attributes for Configuration**
```html
<div data-controller="cart" data-cart-item-id="123">
  <button data-action="click->cart#removeItem">Remove</button>
</div>
```

**2. Targets for DOM References**
```javascript
static targets = ["quantity", "total"]

updateTotal() {
  this.totalTarget.textContent = "$" + newTotal
}
```

**3. Fetch for AJAX**
```javascript
async updateQuantity(event) {
  const response = await fetch(`/cart_items/${itemId}`, {
    method: 'PATCH',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ quantity: newQuantity })
  })
  const data = await response.json()
  this.refreshTotal(data.total)
}
```

**Benefits for Internship Projects:**
- ✅ Minimal JavaScript knowledge needed
- ✅ No build tools required (importmap)
- ✅ Rails-centric (not fighting the framework)
- ✅ Easy to test
- ✅ Progressive enhancement compatible

---

## What This Project Demonstrates

For internship evaluation, this shows:

**Technical Skills:**
- ✅ Full-stack Rails development
- ✅ Database design and normalization
- ✅ RESTful API design
- ✅ Modern frontend (Stimulus)
- ✅ Responsive design (Tailwind)

**Software Engineering:**
- ✅ Following conventions
- ✅ Clean code organization
- ✅ Proper validations
- ✅ Error handling
- ✅ Security basics (strong params, CSRF)

**Business Domain:**
- ✅ E-commerce understanding
- ✅ Cart/checkout flow
- ✅ Inventory management
- ✅ Order processing

**NOT Over-Engineered:**
- ✅ Appropriate complexity for internship
- ✅ Maintainable by junior devs
- ✅ Well-documented
- ✅ Room to grow

---

## Next Steps for Learning

If you want to expand your skills:

1. **Add Authentication**
   - Devise gem
   - Session management
   - Remember me functionality

2. **Add Authorization**
   - Pundit or CanCanCan
   - Admin-only actions
   - Role-based access

3. **Testing**
   - RSpec for models/controllers
   - Capybara for system tests
   - FactoryBot for test data

4. **Performance**
   - Database indexing
   - N+1 query prevention (includes)
   - Caching strategies

5. **Deployment**
   - Heroku or Render
   - Production database (PostgreSQL)
   - Environment variables

---

**This architecture balances:**
- 💡 Learning opportunities
- 🎯 Real-world patterns
- 🚀 Portfolio readiness
- 📚 Rails best practices
