class OrdersController < ApplicationController
  before_action :set_order, only: [:show, :edit, :update, :destroy]

  # GET /orders or /orders.json
  def index
    # Normally would filter by current_user
    @orders = Order.includes(:order_items, :shipping_address).order(created_at: :desc)
    respond_to do |format|
      format.html
      format.json { render json: @orders.as_json(include: [:order_items, :shipping_address]) }
    end
  end

  # GET /orders/1 or /orders/1.json
  def show
    respond_to do |format|
      format.html
      format.json do
        render json: @order.as_json(
          include: {
            order_items: {
              include: {
                product_variant: {
                  include: { product: { only: [:id, :name] } }
                }
              }
            },
            shipping_address: {}
          }
        )
      end
    end
  end

  # GET /orders/1/edit
  def edit
  end

  # PATCH/PUT /orders/1 or /orders/1.json
  def update
    respond_to do |format|
      if @order.update(order_update_params)
        format.html { redirect_to @order, notice: "Order was successfully updated." }
        format.json { render json: @order }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: { errors: @order.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /orders/1 or /orders/1.json
  def destroy
    @order.destroy!

    respond_to do |format|
      format.html { redirect_to orders_path, notice: "Order was successfully deleted." }
      format.json { head :no_content }
    end
  end

  # GET /orders/new
  def new
    @order = Order.new
    @order.build_shipping_address
    @cart = find_cart
    
    if @cart.nil? || @cart.cart_items.empty?
      redirect_to my_cart_path, alert: "Your cart is empty"
    end
  end

  # POST /orders or /orders.json
  def create
    @cart = find_cart
    
    if @cart.nil? || @cart.cart_items.empty?
      respond_to do |format|
        format.html { redirect_to my_cart_path, alert: "Your cart is empty" }
        format.json { render json: { error: "Cart is empty" }, status: :unprocessable_entity }
      end
      return
    end

    # For now, use a temporary user or require authentication
    user = current_user || User.first # TODO: Replace with proper authentication

    begin
      @order = Order.create_from_cart(@cart, user, shipping_address_params)
      
      respond_to do |format|
        format.html { redirect_to @order, notice: "Order placed successfully!" }
        format.json { render json: @order, status: :created }
      end
    rescue ActiveRecord::RecordInvalid => e
      respond_to do |format|
        format.html do
          @order = Order.new
          @order.build_shipping_address
          flash.now[:alert] = e.message
          render :new, status: :unprocessable_entity
        end
        format.json { render json: { errors: e.message }, status: :unprocessable_entity }
      end
    end
  end

  private

  def set_order
    @order = Order.includes(:order_items, :shipping_address).find(params[:id])
  end

  def find_cart
    if current_user
      current_user.cart
    else
      Cart.find_by(session_id: session.id.to_s, status: 'active')
    end
  end

  def shipping_address_params
    params.require(:shipping_address).permit(:city, :district, :apartment_details, :phone_number)
  end

  def order_update_params
    params.require(:order).permit(:status)
  end

  # Placeholder for authentication
  def current_user
    # TODO: Implement actual authentication
    nil
  end
end
