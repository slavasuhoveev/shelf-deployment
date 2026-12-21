output "availability_domains" {
  description = "Available OCI availability domains"

  value = [
    for ad in data.oci_identity_availability_domains.available.availability_domains :
    ad.name
  ]
}
