import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="cart"
export default class extends Controller {
  static targets = ["item", "quantity", "subtotal", "totalPrice", "totalItems"]

  connect() {
    console.log("Cart controller connected")
  }

  async addItem(event) {
    event.preventDefault()
    
    const form = event.target.closest("form")
    const formData = new FormData(form)

    try {
      const response = await fetch("/cart_items", {
        method: "POST",
        body: formData,
        headers: {
          "X-CSRF-Token": this.getCSRFToken(),
          "Accept": "application/json"
        }
      })

      const data = await response.json()

      if (response.ok) {
        this.showNotification(data.message || "Item added to cart")
        this.updateCartBadge()
      } else {
        this.showNotification(data.errors?.join(", ") || "Failed to add item", "error")
      }
    } catch (error) {
      console.error("Error adding to cart:", error)
      this.showNotification("An error occurred", "error")
    }
  }

  async updateQuantity(event) {
    const input = event.target
    const itemId = input.dataset.itemId
    const quantity = parseInt(input.value)

    if (quantity < 1) {
      input.value = 1
      return
    }

    await this.updateCartItem(itemId, quantity)
  }

  async increaseQuantity(event) {
    const button = event.target
    const itemId = button.dataset.itemId
    const quantityInput = this.element.querySelector(`input[data-item-id="${itemId}"]`)
    
    if (quantityInput) {
      const newQuantity = parseInt(quantityInput.value) + 1
      quantityInput.value = newQuantity
      await this.updateCartItem(itemId, newQuantity)
    }
  }

  async decreaseQuantity(event) {
    const button = event.target
    const itemId = button.dataset.itemId
    const quantityInput = this.element.querySelector(`input[data-item-id="${itemId}"]`)
    
    if (quantityInput) {
      const currentQuantity = parseInt(quantityInput.value)
      if (currentQuantity > 1) {
        const newQuantity = currentQuantity - 1
        quantityInput.value = newQuantity
        await this.updateCartItem(itemId, newQuantity)
      }
    }
  }

  async updateCartItem(itemId, quantity) {
    try {
      const response = await fetch(`/cart_items/${itemId}`, {
        method: "PATCH",
        headers: {
          "Content-Type": "application/json",
          "X-CSRF-Token": this.getCSRFToken(),
          "Accept": "application/json"
        },
        body: JSON.stringify({
          cart_item: { quantity: quantity }
        })
      })

      const data = await response.json()

      if (response.ok) {
        // Update subtotal for this item
        const itemElement = this.element.querySelector(`[data-item-id="${itemId}"]`)
        if (itemElement) {
          const subtotalElement = itemElement.querySelector("[data-cart-target='subtotal']")
          if (subtotalElement) {
            subtotalElement.textContent = `$${data.subtotal.toFixed(2)}`
          }
        }

        // Refresh cart totals
        await this.refreshCartTotals()
      } else {
        this.showNotification(data.errors?.join(", ") || "Failed to update", "error")
      }
    } catch (error) {
      console.error("Error updating cart item:", error)
      this.showNotification("An error occurred", "error")
    }
  }

  async refreshCartTotals() {
    try {
      const response = await fetch("/cart.json", {
        headers: {
          "Accept": "application/json"
        }
      })

      const data = await response.json()

      if (this.hasTotalPriceTarget) {
        this.totalPriceTarget.textContent = `$${data.total_price.toFixed(2)}`
      }

      if (this.hasTotalItemsTarget) {
        this.totalItemsTarget.textContent = data.total_items
      }

      this.updateCartBadge(data.total_items)
    } catch (error) {
      console.error("Error refreshing cart totals:", error)
    }
  }

  async removeItem(event) {
    if (!confirm("Remove this item from your cart?")) {
      event.preventDefault()
    }
  }

  updateCartBadge(count) {
    // Update cart badge in navigation if it exists
    const badge = document.querySelector("[data-cart-badge]")
    if (badge && count !== undefined) {
      badge.textContent = count
      badge.classList.toggle("hidden", count === 0)
    }
  }

  showNotification(message, type = "success") {
    // Simple notification - could be enhanced with a toast library
    const alertClass = type === "error" ? "alert-error" : "alert-success"
    
    // Create notification element
    const notification = document.createElement("div")
    notification.className = `fixed top-4 right-4 px-6 py-3 rounded shadow-lg z-50 ${
      type === "error" ? "bg-red-500" : "bg-green-500"
    } text-white`
    notification.textContent = message

    document.body.appendChild(notification)

    // Remove after 3 seconds
    setTimeout(() => {
      notification.remove()
    }, 3000)
  }

  getCSRFToken() {
    const meta = document.querySelector('meta[name="csrf-token"]')
    return meta ? meta.content : ""
  }
}
