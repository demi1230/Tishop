class ProductsController < ApplicationController
  before_action :set_product, only: [:show, :edit, :update, :destroy]

  # GET /products or /products.json
  def index
    @products = Product.includes(:category, :brand, :product_variants).all

    # Support filtering for AJAX/Stimulus
    @products = @products.where(category_id: params[:category_id]) if params[:category_id].present?
    @products = @products.where(brand_id: params[:brand_id]) if params[:brand_id].present?
    @products = @products.where("name LIKE ?", "%#{params[:search]}%") if params[:search].present?

    respond_to do |format|
      format.html
      format.json do
        render json: @products.as_json(
          include: {
            category: { only: [:id, :name] },
            brand: { only: [:id, :name] },
            product_variants: { only: [:id, :sku, :name, :price, :sale_price, :stock_quantity] }
          }
        )
      end
    end
  end

  # GET /products/1 or /products/1.json
  def show
    respond_to do |format|
      format.html
      format.json do
        render json: @product.as_json(
          include: {
            category: { only: [:id, :name] },
            brand: { only: [:id, :name] },
            product_variants: {},
            product_specifications: { include: :category_attribute }
          }
        )
      end
    end
  end

  # GET /products/new
  def new
    @product = Product.new
    @product.product_variants.build
    @categories = Category.all
    @brands = Brand.all
  end

  # GET /products/1/edit
  def edit
    @categories = Category.all
    @brands = Brand.all
  end

  # POST /products or /products.json
  def create
    @product = Product.new(product_params)

    respond_to do |format|
      if @product.save
        format.html { redirect_to @product, notice: "Product was successfully created." }
        format.json { render json: @product, status: :created }
      else
        format.html do
          @categories = Category.all
          @brands = Brand.all
          render :new, status: :unprocessable_entity
        end
        format.json { render json: { errors: @product.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /products/1 or /products/1.json
  def update
    respond_to do |format|
      if @product.update(product_params)
        format.html { redirect_to @product, notice: "Product was successfully updated." }
        format.json { render json: @product }
      else
        format.html do
          @categories = Category.all
          @brands = Brand.all
          render :edit, status: :unprocessable_entity
        end
        format.json { render json: { errors: @product.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /products/1 or /products/1.json
  def destroy
    @product.destroy!

    respond_to do |format|
      format.html { redirect_to products_path, notice: "Product was successfully deleted." }
      format.json { head :no_content }
    end
  end

  private

  def set_product
    @product = Product.includes(:category, :brand, :product_variants, :product_specifications).find(params[:id])
  end

  def product_params
    params.require(:product).permit(
      :name,
      :description,
      :category_id,
      :brand_id,
      product_variants_attributes: [:id, :sku, :name, :price, :sale_price, :stock_quantity, :_destroy]
    )
  end
end
