class CartsController < ApplicationController
  before_action :set_cart, only: [:show]
  before_action :set_cart_by_id, only: [:edit, :update, :destroy]

  # GET /carts or /carts.json
  def index
    @carts = Cart.includes(:user, :cart_items).all.order(created_at: :desc)
    respond_to do |format|
      format.html
      format.json do
        render json: @carts.as_json(
          include: {
            user: { only: [:id, :email, :first_name, :last_name] }
          },
          methods: [:total_price, :total_items]
        )
      end
    end
  end

  # GET /cart
  def show
    @cart_items = @cart.cart_items.includes(product_variant: { product: [:brand, :category] })
    respond_to do |format|
      format.html
      format.json do
        render json: {
          cart: @cart.as_json(only: [:id, :status]),
          cart_items: @cart_items.as_json(
            include: {
              product_variant: {
                include: {
                  product: {
                    only: [:id, :name],
                    include: {
                      brand: { only: [:id, :name] },
                      category: { only: [:id, :name] }
                    }
                  }
                }
              }
            },
            methods: [:subtotal]
          ),
          total_price: @cart.total_price,
          total_items: @cart.total_items
        }
      end
    end
  end

  # GET /carts/1/edit
  def edit
    @cart_items = @cart.cart_items.includes(product_variant: { product: [:brand, :category] })
  end

  # PATCH/PUT /carts/1 or /carts/1.json
  def update
    respond_to do |format|
      if @cart.update(cart_params)
        format.html { redirect_to carts_path, notice: "Cart was successfully updated." }
        format.json { render json: @cart }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: { errors: @cart.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /carts/1 or /carts/1.json
  def destroy
    @cart.destroy!

    respond_to do |format|
      format.html { redirect_to carts_path, notice: "Cart was successfully deleted." }
      format.json { head :no_content }
    end
  end

  private

  def set_cart
    # Find or create cart for current user or guest session
    if current_user
      @cart = current_user.cart || current_user.create_cart!(status: 'active')
    else
      @cart = Cart.find_by(session_id: session.id.to_s, status: 'active')
      @cart ||= Cart.create!(session_id: session.id.to_s, status: 'active')
    end
  end

  def set_cart_by_id
    @cart = Cart.find(params[:id])
  end

  def cart_params
    params.require(:cart).permit(:status)
  end

  # Placeholder for authentication - replace with actual authentication logic
  def current_user
    # TODO: Implement actual authentication
    # For now, returns nil (guest user)
    nil
  end
end
