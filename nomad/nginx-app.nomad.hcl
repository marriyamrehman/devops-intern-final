
variable "image_tag" {
  type = string
}
job "devops-nginx" {
  datacenters = ["dc1"]
  type        = "service"

  group "nginx" {
    count          = 1
    shutdown_delay = "30s"

    network {
      port "http" {
        to = 8080
      }
    }

    service {
      name     = "devops-nginx"
      provider = "consul"
      port     = "http"

      check {
        name     = "nginx-health"
        type     = "http"
        port     = "http"
        path     = "/healthz"
        interval = "10s"
        timeout  = "2s"
      }
    }

    restart {
      attempts = 3
      interval = "30m"
      delay    = "15s"
      mode     = "fail"
    }

    reschedule {
      attempts       = 3
      interval       = "1h"
      unlimited      = false
      delay          = "30s"
      delay_function = "exponential"
      max_delay      = "10m"
    }

    update {
      max_parallel     = 1
      min_healthy_time = "10s"
      healthy_deadline = "2m"
      auto_revert      = true
    }

    task "nginx" {
      driver = "docker"

      config {
        image = "ghcr.io/marriyamrehman/devops-intern-final:${var.image_tag}"
        ports = ["http"]
      }

      resources {
        cpu    = 100
        memory = 64
      }
    }
  }
}

