// If you want to use Phoenix channels, run `mix help phx.gen.channel`
// to get started and then uncomment the line below.
// import "./user_socket.js"

// You can include dependencies in two ways.
//
// The simplest option is to put them in assets/vendor and
// import them using relative paths:
//
//     import "../vendor/some-package.js"
//
// Alternatively, you can `npm install some-package --prefix assets` and import
// them using a path starting with the package name:
//
//     import "some-package"
//
// If you have dependencies that try to import CSS, esbuild will generate a separate `app.css` file.
// To load it, simply add a second `<link>` to your `root.html.heex` file.

// Include phoenix_html to handle method=PUT/DELETE in forms and buttons.
import "phoenix_html"
// Establish Phoenix Socket and LiveView configuration.
import { Socket } from "phoenix"
import { LiveSocket } from "phoenix_live_view"
import { hooks as colocatedHooks } from "phoenix-colocated/flix"
import topbar from "../vendor/topbar"

const csrfToken = document.querySelector("meta[name='csrf-token']").getAttribute("content")

let Hooks = {}

Hooks.YoutubePlayer = {
  mounted() {
    this.player = null
    this.timer = null

    // Use DOM events for immediate client-side control (no server round-trip needed)
    this.el.addEventListener("player-toggle-play", () => {
      if (this.player && typeof this.player.getPlayerState === "function") {
        const state = this.player.getPlayerState()
        state === 1 ? this.player.pauseVideo() : this.player.playVideo()
      }
    })

    this.el.addEventListener("player-toggle-mute", () => {
      if (this.player && typeof this.player.isMuted === "function") {
        this.player.isMuted() ? this.player.unMute() : this.player.mute()
      }
    })

    const onPlayerReady = (event) => {
      const container = this.el.closest(".group\\/video")
      const videoOverlay = container ? container.querySelector("#video-overlay") : null
      this.mouseTimer = null

      const showControls = () => {
        if (!videoOverlay) return
        videoOverlay.classList.add("opacity-100")
        clearTimeout(this.mouseTimer)
        this.mouseTimer = setTimeout(() => {
          videoOverlay.classList.remove("opacity-100")
        }, 5000)
      }

      const hideControls = () => {
        if (!videoOverlay) return
        clearTimeout(this.mouseTimer)
        videoOverlay.classList.remove("opacity-100")
      }

      if (container) {
        container.addEventListener("mousemove", showControls)
        container.addEventListener("mouseleave", hideControls)
        container.addEventListener("mouseenter", showControls)
      }

      // Seeking Functionality
      const progressContainer = document.getElementById("progress-container")
      if (progressContainer) {
        progressContainer.addEventListener("click", (e) => {
          if (this.player && this.player.getDuration) {
            const rect = progressContainer.getBoundingClientRect()
            const x = e.clientX - rect.left
            const percent = x / rect.width
            const seekTime = percent * this.player.getDuration()
            this.player.seekTo(seekTime, true)
          }
        })
      }

      // Mobile/Tap Toggle for Controls
      if (videoOverlay) {
        videoOverlay.addEventListener("click", (e) => {
          // Only toggle if clicking the overlay itself (not the buttons) or the progress bar background
          if (e.target.id === "video-overlay" || e.target.id === "progress-container") {
            // If already shown, this manual click can act as a trigger or toggle
            showControls()
          }
        })
      }

      this.timer = setInterval(() => {
        if (this.player && this.player.getCurrentTime) {
          const time = this.player.getCurrentTime()
          const total = this.player.getDuration()
          const percent = (time / (total || 1)) * 100
          const progressBar = document.getElementById("progress-bar")
          if (progressBar) progressBar.style.width = `${percent}%`

          // Update Mute Icon
          const muteIcon = document.getElementById("mute-icon")
          const unmuteIcon = document.getElementById("unmute-icon")
          if (muteIcon && unmuteIcon) {
            if (this.player.isMuted()) {
              muteIcon.classList.remove("hidden")
              unmuteIcon.classList.add("hidden")
            } else {
              muteIcon.classList.add("hidden")
              unmuteIcon.classList.remove("hidden")
            }
          }
        }
      }, 100)
    }

    const onStateChange = (event) => {
      const playIcon = document.getElementById("play-icon")
      const pauseIcon = document.getElementById("pause-icon")
      if (playIcon && pauseIcon) {
        if (event.data === 1) { // Playing
          playIcon.classList.add("hidden")
          pauseIcon.classList.remove("hidden")
        } else { // Paused or buffering
          playIcon.classList.remove("hidden")
          pauseIcon.classList.add("hidden")
        }
      }
    }

    const initPlayer = () => {
      if (this.player) return // Already initialized
      this.player = new YT.Player(this.el.id, {
        events: {
          'onReady': onPlayerReady,
          'onStateChange': onStateChange
        }
      })
    }

    if (window.YT && window.YT.Player) {
      initPlayer()
    } else {
      const existingScript = document.getElementById("youtube-api-script")
      if (!existingScript) {
        window.onYouTubeIframeAPIReady = initPlayer
        const tag = document.createElement('script')
        tag.id = "youtube-api-script"
        tag.src = "https://www.youtube.com/iframe_api"
        document.head.appendChild(tag)
      } else {
        // Script is loading, poll for YT availability
        const pollYT = setInterval(() => {
          if (window.YT && window.YT.Player) {
            initPlayer()
            clearInterval(pollYT)
          }
        }, 100)
      }
    }
  },
  destroyed() {
    if (this.timer) clearInterval(this.timer)
  }
}

const liveSocket = new LiveSocket("/live", Socket, {
  longPollFallbackMs: 2500,
  params: { _csrf_token: csrfToken },
  hooks: { ...colocatedHooks, ...Hooks },
})

// Show progress bar on live navigation and form submits
topbar.config({ barColors: { 0: "#29d" }, shadowColor: "rgba(0, 0, 0, .3)" })
window.addEventListener("phx:page-loading-start", _info => topbar.show(300))
window.addEventListener("phx:page-loading-stop", _info => topbar.hide())

// connect if there are any LiveViews on the page
liveSocket.connect()

// expose liveSocket on window for web console debug logs and latency simulation:
// >> liveSocket.enableDebug()
// >> liveSocket.enableLatencySim(1000)  // enabled for duration of browser session
// >> liveSocket.disableLatencySim()
window.liveSocket = liveSocket

// The lines below enable quality of life phoenix_live_reload
// development features:
//
//     1. stream server logs to the browser console
//     2. click on elements to jump to their definitions in your code editor
//
if (process.env.NODE_ENV === "development") {
  window.addEventListener("phx:live_reload:attached", ({ detail: reloader }) => {
    // Enable server log streaming to client.
    // Disable with reloader.disableServerLogs()
    reloader.enableServerLogs()

    // Open configured PLUG_EDITOR at file:line of the clicked element's HEEx component
    //
    //   * click with "c" key pressed to open at caller location
    //   * click with "d" key pressed to open at function component definition location
    let keyDown
    window.addEventListener("keydown", e => keyDown = e.key)
    window.addEventListener("keyup", _e => keyDown = null)
    window.addEventListener("click", e => {
      if (keyDown === "c") {
        e.preventDefault()
        e.stopImmediatePropagation()
        reloader.openEditorAtCaller(e.target)
      } else if (keyDown === "d") {
        e.preventDefault()
        e.stopImmediatePropagation()
        reloader.openEditorAtDef(e.target)
      }
    }, true)

    window.liveReloader = reloader
  })
}

