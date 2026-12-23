variable "repositories" {
  description = "Names of the ECR repositories to create, e.g. [\"ticketing-server\", \"ticketing-client\"]."
  type        = set(string)

  validation {
    condition     = alltrue([for r in var.repositories : can(regex("^[a-z0-9]+([._/-][a-z0-9]+)*$", r))])
    error_message = "Repository names must be lowercase letters, digits and . _ - / separators."
  }
}

variable "name_prefix" {
  description = "Optional prefix (namespace) for repository names, e.g. \"zn-dev\" gives zn-dev/ticketing-server."
  type        = string
  default     = ""
}

variable "image_tag_mutability" {
  description = "IMMUTABLE prevents a tag (e.g. v1.2.0) from being overwritten with different image content."
  type        = string
  default     = "IMMUTABLE"

  validation {
    condition     = contains(["MUTABLE", "IMMUTABLE"], var.image_tag_mutability)
    error_message = "image_tag_mutability must be MUTABLE or IMMUTABLE."
  }
}

variable "keep_tagged_images" {
  description = "Number of most recent tagged images to keep per repository."
  type        = number
  default     = 20

  validation {
    condition     = var.keep_tagged_images >= 1
    error_message = "keep_tagged_images must be at least 1."
  }
}

variable "untagged_expiry_days" {
  description = "Days after which untagged images (old layers from re-pushed tags, failed builds) are deleted."
  type        = number
  default     = 7

  validation {
    condition     = var.untagged_expiry_days >= 1
    error_message = "untagged_expiry_days must be at least 1."
  }
}

variable "kms_key_arn" {
  description = "Customer-managed KMS key for encryption. Null uses AES256 (AWS-managed)."
  type        = string
  default     = null
}

variable "force_delete" {
  description = "Allow destroying repositories that still contain images. Keep false outside throwaway environments."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Extra tags applied to every repository."
  type        = map(string)
  default     = {}
}
