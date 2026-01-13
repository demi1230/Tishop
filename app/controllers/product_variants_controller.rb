class ProductVariantsController < ApplicationController
  before_action :set_product
  before_action :set_product_variant, only: [:show, :edit, :update, :destroy]

  # GET /products/:product_id/product_variants or /products/:product_id/product_variants.json
  def index
    @product_variants = @product.product_variants
    respond_to do |format|
      format.html
      format.json { render json: @product_variants }
    end
  end

  # GET /products/:product_id/product_variants/1 or /products/:product_id/product_variants/1.json
  def show
    respond_to do |format|
      format.html
      format.json { render json: @product_variant.as_json(include: :product) }
    end
  end

  # GET /products/:product_id/product_variants/new
  def new
    @product_variant = @product.product_variants.build
  end

  # GET /products/:product_id/product_variants/1/edit
  def edit
  end

  # POST /products/:product_id/product_variants or /products/:product_id/product_variants.json
  def create
    @product_variant = @product.product_variants.build(product_variant_params)

    respond_to do |format|
      if @product_variant.save
        format.html { redirect_to [@product, @product_variant], notice: "Product variant was successfully created." }
        format.json { render json: @product_variant, status: :created }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: { errors: @product_variant.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /products/:product_id/product_variants/1 or /products/:product_id/product_variants/1.json
  def update
    respond_to do |format|
      if @product_variant.update(product_variant_params)
        format.html { redirect_to [@product, @product_variant], notice: "Product variant was successfully updated." }
        format.json { render json: @product_variant }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: { errors: @product_variant.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /products/:product_id/product_variants/1 or /products/:product_id/product_variants/1.json
  def destroy
    @product_variant.destroy!

    respond_to do |format|
      format.html { redirect_to product_product_variants_path(@product), notice: "Product variant was successfully deleted." }
      format.json { head :no_content }
    end
  end

  private

  def set_product
    @product = Product.find(params[:product_id])
  end

  def set_product_variant
    @product_variant = @product.product_variants.find(params[:id])
  end

  def product_variant_params
    params.require(:product_variant).permit(:sku, :name, :price, :sale_price, :stock_quantity)
  end
end
