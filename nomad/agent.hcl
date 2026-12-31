plugin "docker" {
  config {
    volumes {
      enabled = true
    }

    allow_privileged = false
  }
}
