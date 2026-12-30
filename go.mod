module github.com/fabiocicerchia/expiry-radar

go 1.26

// Minimum build toolchain: every govulncheck finding on this module is a
// stdlib CVE fixed by 1.26.11 (crypto/tls, encoding/asn1, encoding/xml,
// html/template, net/http, net/url) or 1.26.12 (net/http/httputil).
toolchain go1.26.12

require (
	github.com/aws/aws-sdk-go-v2 v1.51.2
	github.com/aws/aws-sdk-go-v2/config v1.34.3
	github.com/aws/aws-sdk-go-v2/service/acm v1.56.2
	github.com/aws/aws-sdk-go-v2/service/acmpca v1.60.3
	github.com/aws/aws-sdk-go-v2/service/iam v1.72.3
	github.com/aws/aws-sdk-go-v2/service/rds v1.139.2
	github.com/aws/aws-sdk-go-v2/service/route53domains v1.49.3
	github.com/aws/aws-sdk-go-v2/service/secretsmanager v1.53.3
	github.com/aws/aws-sdk-go-v2/service/sts v1.57.3
)

require (
	github.com/aws/aws-sdk-go-v2/credentials v1.22.3 // indirect
	github.com/aws/aws-sdk-go-v2/feature/ec2/imds v1.20.17 // indirect
	github.com/aws/aws-sdk-go-v2/internal/configsources v1.5.20 // indirect
	github.com/aws/aws-sdk-go-v2/internal/endpoints/v2 v2.8.20 // indirect
	github.com/aws/aws-sdk-go-v2/internal/v4a v1.5.20 // indirect
	github.com/aws/aws-sdk-go-v2/service/internal/accept-encoding v1.13.32 // indirect
	github.com/aws/aws-sdk-go-v2/service/internal/presigned-url v1.14.20 // indirect
	github.com/aws/aws-sdk-go-v2/service/signin v1.16.3 // indirect
	github.com/aws/aws-sdk-go-v2/service/sso v1.41.3 // indirect
	github.com/aws/aws-sdk-go-v2/service/ssooidc v1.46.3 // indirect
	github.com/aws/smithy-go v1.32.0 // indirect
)
