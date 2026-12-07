# AWS DNS and certificates

The `shelful.club` registration, authoritative Route 53 public hosted zone,
and application hosting have independent lifecycles. The dev root reads an
existing zone by name. Verify that registrar delegation points at the intended
public zone, and preserve registration and zone across
[dev teardown](teardown.md) or a future hosting move.

## Certificate validation

The [ACM module](../../terraform/aws/modules/acm/) requests a certificate for
`dev.shelful.club` and `*.dev.shelful.club`. The wildcard covers
`api.dev.shelful.club` and `auth.dev.shelful.club`. It manages a validation
CNAME for the base name and relies on ACM using the same DNS validation
record for the base and wildcard names. This runs with `enable_dns=false`.
Keep the CNAME for renewals while the certificate is in use.
See [ACM DNS validation](https://docs.aws.amazon.com/acm/latest/userguide/dns-validation.html).

Verify the first real plan can derive known `for_each` keys from ACM's
computed `domain_validation_options`. Also verify base/wildcard record
deduplication and reconcile any pre-existing validation CNAME under the
correct ownership before applying. A previously created record can collide
with the new managed record.

## Application aliases

When `enable_dns=true`, the [DNS module](../../terraform/aws/modules/dns/)
looks up a load balancer by `elbv2.k8s.aws/cluster` and creates Route 53 A
aliases for `dev.shelful.club`, `api.dev.shelful.club`, and
`auth.dev.shelful.club`. The aliases use the `dualstack.` name and hosted
zone ID of the load balancer, with `evaluate_target_health=false`. The tag
lookup assumes a unique matching ALB. If several load balancers match, refine
the lookup before publishing records.

Enable the aliases only once the Ingress has a healthy ALB and the expected
certificate. DNS resolves those names to the load balancer. The ALB handles
traffic routing. During teardown, remove the aliases while the ALB is still
present so Terraform's lookup can resolve during planning. See the
[deployment sequence](deployment.md#publish-application-dns).
