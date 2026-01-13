class CartItemsController < ApplicationController
  before_action :set_cart
  before_action :set_cart_item, only: [:update, :destroy]

  # POST /cart_items or /cart_items.json
  def create
    # Check if variant already in cart
    @cart_item = @cart.cart_items.find_by(product_variant_id: cart_item_params[:product_variant_id])

    respond_to do |format|
      if @cart_item
        # Update quantity if already exists
        @cart_item.quantity += cart_item_params[:quantity].to_i
        if @cart_item.save
          format.html { redirect_to my_cart_path, notice: "Cart updated successfully." }
          format.json { render json: { cart_item: @cart_item, message: "Quantity updated" }, status: :ok }
        else
          format.html { redirect_to my_cart_path, alert: @cart_item.errors.full_messages.join(", ") }
          format.json { render json: { errors: @cart_item.errors.full_messages }, status: :unprocessable_entity }
        end
      else
        # Create new cart item
        @cart_item = @cart.cart_items.build(cart_item_params)
        if @cart_item.save
          format.html { redirect_to my_cart_path, notice: "Item added to cart." }
          format.json { render json: { cart_item: @cart_item, message: "Added to cart" }, status: :created }
        else
          format.html { redirect_to my_cart_path, alert: @cart_item.errors.full_messages.join(", ") }
          format.json { render json: { errors: @cart_item.errors.full_messages }, status: :unprocessable_entity }
        end
      end
    end
  end

  # PATCH/PUT /cart_items/1 or /cart_items/1.json
  def update
    respond_to do |format|
      if @cart_item.update(cart_item_params)
        format.html { redirect_to my_cart_path, notice: "Cart item updated." }
        format.json { render json: { cart_item: @cart_item, subtotal: @cart_item.subtotal }, status: :ok }
      else
        format.html { redirect_to my_cart_path, alert: @cart_item.errors.full_messages.join(", ") }
        format.json { render json: { errors: @cart_item.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /cart_items/1 or /cart_items/1.json
  def destroy
    @cart_item.destroy!

    respond_to do |format|
      format.html { redirect_to my_cart_path, notice: "Item removed from cart." }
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

  def set_cart_item
    @cart_item = @cart.cart_items.find(params[:id])
  end

  def cart_item_params
    params.require(:cart_item).permit(:product_variant_id, :quantity)
  end

  # Placeholder for authentication
  def current_user
    # TODO: Implement actual authentication
    nil
  end
end
