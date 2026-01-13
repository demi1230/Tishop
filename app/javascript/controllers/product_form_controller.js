import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="product-form"
export default class extends Controller {
  static targets = ["modal", "form"]

  connect() {
    console.log("Product form controller connected")
  }

  openModal() {
    if (this.hasModalTarget) {
      this.modalTarget.classList.remove("hidden")
      document.body.classList.add("overflow-hidden")
    }
  }

  closeModal(event) {
    // Close modal if clicking outside or on close button
    if (event.target === this.modalTarget || event.target.dataset.action === "product-form#closeModal") {
      this.modalTarget.classList.add("hidden")
      document.body.classList.remove("overflow-hidden")
    }
  }

  // Handle form submission via Turbo
  async submitForm(event) {
    event.preventDefault()
    
    const formData = new FormData(this.formTarget)
    const url = this.formTarget.action
    const method = this.formTarget.method

    try {
      const response = await fetch(url, {
        method: method,
        body: formData,
        headers: {
          "X-CSRF-Token": this.getCSRFToken(),
          "Accept": "application/json"
        }
      })

      const data = await response.json()

      if (response.ok) {
        // Success - redirect or close modal
        if (data.id) {
          window.location.href = `/products/${data.id}`
        } else {
          this.closeModal({ target: this.modalTarget })
        }
      } else {
        // Display errors
        this.displayErrors(data.errors)
      }
    } catch (error) {
      console.error("Form submission error:", error)
      alert("An error occurred. Please try again.")
    }
  }

  displayErrors(errors) {
    // Simple error display - could be enhanced
    if (errors && errors.length > 0) {
      alert(errors.join("\n"))
    }
  }

  getCSRFToken() {
    const meta = document.querySelector('meta[name="csrf-token"]')
    return meta ? meta.content : ""
  }

  // Add dynamic variant fields
  addVariant(event) {
    event.preventDefault()
    
    const variantsContainer = this.element.querySelector("[data-variants-container]")
    if (!variantsContainer) return

    const timestamp = new Date().getTime()
    const newVariantHTML = this.variantTemplate(timestamp)
    
    variantsContainer.insertAdjacentHTML("beforeend", newVariantHTML)
  }

  variantTemplate(index) {
    return `
      <div class="bg-gray-50 p-4 rounded mb-4">
        <div class="grid grid-cols-2 gap-4">
          <div>
            <label class="block text-sm font-medium mb-2">SKU</label>
            <input type="text" name="product[product_variants_attributes][${index}][sku]" class="w-full border rounded px-3 py-2">
          </div>
          <div>
            <label class="block text-sm font-medium mb-2">Variant Name</label>
            <input type="text" name="product[product_variants_attributes][${index}][name]" class="w-full border rounded px-3 py-2">
          </div>
          <div>
            <label class="block text-sm font-medium mb-2">Price</label>
            <input type="number" step="0.01" name="product[product_variants_attributes][${index}][price]" class="w-full border rounded px-3 py-2">
          </div>
          <div>
            <label class="block text-sm font-medium mb-2">Sale Price</label>
            <input type="number" step="0.01" name="product[product_variants_attributes][${index}][sale_price]" class="w-full border rounded px-3 py-2">
          </div>
          <div>
            <label class="block text-sm font-medium mb-2">Stock Quantity</label>
            <input type="number" name="product[product_variants_attributes][${index}][stock_quantity]" class="w-full border rounded px-3 py-2">
          </div>
        </div>
      </div>
    `
  }
}
