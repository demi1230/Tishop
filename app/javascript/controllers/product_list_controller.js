import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="product-list"
export default class extends Controller {
  static targets = ["search", "category", "brand", "results"]

  connect() {
    console.log("Product list controller connected")
  }

  async filter() {
    const search = this.searchTarget.value
    const categoryId = this.categoryTarget.value
    const brandId = this.brandTarget.value

    const params = new URLSearchParams()
    if (search) params.append("search", search)
    if (categoryId) params.append("category_id", categoryId)
    if (brandId) params.append("brand_id", brandId)

    try {
      const response = await fetch(`/products.json?${params.toString()}`, {
        headers: {
          "Accept": "application/json"
        }
      })

      if (!response.ok) throw new Error("Failed to fetch products")

      const products = await response.json()
      this.updateResults(products)
    } catch (error) {
      console.error("Error filtering products:", error)
    }
  }

  updateResults(products) {
    if (products.length === 0) {
      this.resultsTarget.innerHTML = `
        <div class="p-8 text-center text-gray-500">
          No products found matching your criteria.
        </div>
      `
      return
    }

    const tableHTML = `
      <table class="min-w-full divide-y divide-gray-200">
        <thead class="bg-gray-50">
          <tr>
            <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">Name</th>
            <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">Category</th>
            <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">Brand</th>
            <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">Variants</th>
            <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">Actions</th>
          </tr>
        </thead>
        <tbody class="bg-white divide-y divide-gray-200">
          ${products.map(product => this.renderProductRow(product)).join("")}
        </tbody>
      </table>
    `

    this.resultsTarget.innerHTML = tableHTML
  }

  renderProductRow(product) {
    return `
      <tr>
        <td class="px-6 py-4">
          <a href="/products/${product.id}" class="text-blue-600 hover:underline">${product.name}</a>
        </td>
        <td class="px-6 py-4">${product.category.name}</td>
        <td class="px-6 py-4">${product.brand.name}</td>
        <td class="px-6 py-4">${product.product_variants.length}</td>
        <td class="px-6 py-4">
          <div class="flex gap-2">
            <a href="/products/${product.id}/edit" class="text-blue-600 hover:underline">Edit</a>
            <form action="/products/${product.id}" method="post" data-turbo-confirm="Are you sure?">
              <input type="hidden" name="_method" value="delete">
              <input type="hidden" name="authenticity_token" value="${this.getCSRFToken()}">
              <button type="submit" class="text-red-600 hover:underline">Delete</button>
            </form>
          </div>
        </td>
      </tr>
    `
  }

  getCSRFToken() {
    const meta = document.querySelector('meta[name="csrf-token"]')
    return meta ? meta.content : ""
  }
}
