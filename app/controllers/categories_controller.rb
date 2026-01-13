class CategoriesController < ApplicationController
  before_action :set_category, only: [:show, :edit, :update, :destroy]

  # GET /categories or /categories.json
  def index
    @categories = Category.includes(:parent).all
    respond_to do |format|
      format.html
      format.json { render json: @categories.as_json(include: :parent) }
    end
  end

  # GET /categories/1 or /categories/1.json
  def show
    respond_to do |format|
      format.html
      format.json { render json: @category.as_json(include: [:parent, :children, :category_attributes]) }
    end
  end

  # GET /categories/new
  def new
    @category = Category.new
    @parent_categories = Category.root_categories
  end

  # GET /categories/1/edit
  def edit
    @parent_categories = Category.where.not(id: @category.id).root_categories
  end

  # POST /categories or /categories.json
  def create
    @category = Category.new(category_params)

    respond_to do |format|
      if @category.save
        format.html { redirect_to @category, notice: "Category was successfully created." }
        format.json { render json: @category, status: :created }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: { errors: @category.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /categories/1 or /categories/1.json
  def update
    respond_to do |format|
      if @category.update(category_params)
        format.html { redirect_to @category, notice: "Category was successfully updated." }
        format.json { render json: @category }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: { errors: @category.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /categories/1 or /categories/1.json
  def destroy
    @category.destroy!

    respond_to do |format|
      format.html { redirect_to categories_path, notice: "Category was successfully deleted." }
      format.json { head :no_content }
    end
  end

  private

  def set_category
    @category = Category.find(params[:id])
  end

  def category_params
    params.require(:category).permit(:name, :parent_id)
  end
end
