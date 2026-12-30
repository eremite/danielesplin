import { Controller } from "@hotwired/stimulus"
import { Carousel, Modal } from "bootstrap"

export default class extends Controller {
  connect() {
    if (this.element.classList.contains('carousel')) {
      this.showCaption = this.showCaption.bind(this)
      this.element.addEventListener('slide.bs.carousel', this.showCaption)
      const autoplaySwitch = document.getElementById(`${this.element.id}-autoplay`)
      if (autoplaySwitch) { autoplaySwitch.addEventListener('change', this.toggleAutoplaySwitch) }
    }
  }

  disconnect() {
    clearTimeout(this.timeout)
    if (this.element.classList.contains('carousel')) {
      this.element.removeEventListener('slide.bs.carousel', this.showCaption)
      const autoplaySwitch = document.getElementById(`${this.element.id}-autoplay`)
      if (autoplaySwitch) { autoplaySwitch.removeEventListener('change', this.toggleAutoplaySwitch) }
    }
  }

  showCaption(event) {
    const nextIndex = event.to
    const targetCaption = document.getElementById(`${this.element.id}-caption-${nextIndex}`)
    const targetDownload = document.getElementById(`${this.element.id}-download-${nextIndex}`)

    Array.from(document.querySelectorAll('.carousel-captions')).forEach(function(captionElement) {
      captionElement.classList.remove('show');
    })
    if (targetCaption) targetCaption.classList.add('show')
    if (targetDownload) targetDownload.classList.add('show')
  }

  toggleAutoplaySwitch(event) {
    const carouselId = this.id.replace(/-autoplay$/, "")
    const carouselElement = document.getElementById(carouselId)
    if (this.checked) {
      const interval = window.prompt('How many seconds for each photo?', 3)
      Carousel.getOrCreateInstance(carouselElement, { interval: interval * 1000, ride: 'carousel' }).cycle()
    } else {
      Carousel.getOrCreateInstance(carouselElement, { interval: false, ride: false }).pause()
    }
  }

  openPhoto(event) {
    const { photoId } = event.params
    event.preventDefault()
    const item = document.querySelector(`[data-carousel-item-photo-${photoId}-index]`)
    const index = item.dataset[`carouselItemPhoto-${photoId}Index`]
    const carouselId = item.dataset[`carouselItemPhoto-${photoId}Carousel`]
    const modalId = item.dataset[`carouselItemPhoto-${photoId}Modal`]
    Carousel.getOrCreateInstance(document.getElementById(carouselId)).to(index)
    Modal.getOrCreateInstance(document.getElementById(modalId)).show()
    document.querySelector(`#` + modalId + ` .carousel-control-prev`).focus()
  }
}
