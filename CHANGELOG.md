# Changelog

## [4.0.0](https://github.com/act-security/terraform-aws-act/compare/v3.0.0...v4.0.0) (2026-12-29)


### ⚠ BREAKING CHANGES

* **RD-19112:** grant Act's AI service reads ([#21](https://github.com/act-security/terraform-aws-act/issues/21))

### Features

* **RD-19112:** grant Act's AI service reads ([#21](https://github.com/act-security/terraform-aws-act/issues/21)) ([5ce51f0](https://github.com/act-security/terraform-aws-act/commit/5ce51f01ceaf05053b588ca99dbc5c5c9d766239))

## [3.0.0](https://github.com/act-security/terraform-aws-act/compare/v2.0.0...v3.0.0) (2026-12-27)


### ⚠ BREAKING CHANGES

* let Act read an Identity Center encrypted with a customer managed key ([#20](https://github.com/act-security/terraform-aws-act/issues/20))

### Features

* let Act read an Identity Center encrypted with a customer managed key ([#20](https://github.com/act-security/terraform-aws-act/issues/20)) ([5ee2da6](https://github.com/act-security/terraform-aws-act/commit/5ee2da60d7af62760f0c035ffa52be8f7bec473c))

## [2.0.0](https://github.com/act-security/terraform-aws-act/compare/v1.0.0...v2.0.0) (2026-12-27)


### ⚠ BREAKING CHANGES

* grant Act's CodeBuild report group, fleet and sandbox reads and Glue trigger reads ([#22](https://github.com/act-security/terraform-aws-act/issues/22))

### Features

* grant Act's CodeBuild report group, fleet and sandbox reads and Glue trigger reads ([#22](https://github.com/act-security/terraform-aws-act/issues/22)) ([8b2390b](https://github.com/act-security/terraform-aws-act/commit/8b2390bb59e3bd0346ded0a9e675320e7b10a0b7))

## [1.0.0](https://github.com/act-security/terraform-aws-act/compare/v0.3.0...v1.0.0) (2026-12-15)


### Documentation

* declare the module stable at 1.0 ([#17](https://github.com/act-security/terraform-aws-act/issues/17)) ([40572b6](https://github.com/act-security/terraform-aws-act/commit/40572b6ae7c873b9b8e4c96750f45eb2e341f9a0))

## [0.3.0](https://github.com/act-security/terraform-aws-act/compare/v0.2.4...v0.3.0) (2026-12-11)


### ⚠ BREAKING CHANGES

* grant Act's RAM permission, resource policy and share invitation reads ([#15](https://github.com/act-security/terraform-aws-act/issues/15))

### Features

* grant Act's RAM permission, resource policy and share invitation reads ([#15](https://github.com/act-security/terraform-aws-act/issues/15)) ([94b454a](https://github.com/act-security/terraform-aws-act/commit/94b454ae02e4dd369ddff08046fe7adfdc2fbbcf))

## [0.2.4](https://github.com/act-security/terraform-aws-act/compare/v0.2.3...v0.2.4) (2026-12-03)


### Bug Fixes

* sync deployment_version with Act's templates ([#12](https://github.com/act-security/terraform-aws-act/issues/12)) ([fd5e9a0](https://github.com/act-security/terraform-aws-act/commit/fd5e9a06c472a893b8a5deb42bd247a756093366))

## [0.2.3](https://github.com/act-security/terraform-aws-act/compare/v0.2.2...v0.2.3) (2026-12-03)


### Features

* split the organization permissions boundary into management and member values ([#10](https://github.com/act-security/terraform-aws-act/issues/10)) ([8c1024c](https://github.com/act-security/terraform-aws-act/commit/8c1024c6932a312ddc41cf09343527ad0baa89a9))

## [0.2.2](https://github.com/act-security/terraform-aws-act/compare/v0.2.1...v0.2.2) (2026-12-02)


### Bug Fixes

* sync deployment_version with Act's templates ([#8](https://github.com/act-security/terraform-aws-act/issues/8)) ([fb7a764](https://github.com/act-security/terraform-aws-act/commit/fb7a764df459734f2e86d3fbc6f32f2487d4281a))

## [0.2.1](https://github.com/act-security/terraform-aws-act/compare/v0.2.0...v0.2.1) (2026-11-30)


### Features

* permissions_boundary_policy for management and member roles ([#6](https://github.com/act-security/terraform-aws-act/issues/6)) ([3fd33d5](https://github.com/act-security/terraform-aws-act/commit/3fd33d59beb9c07e39f17f0a3894dc8a4c320039))

## [0.2.0](https://github.com/act-security/terraform-aws-act/compare/v0.1.0...v0.2.0) (2026-11-23)


### ⚠ BREAKING CHANGES

* grant Act's Cloud WAN and Network Firewall reads ([#4](https://github.com/act-security/terraform-aws-act/issues/4))

### Features

* grant Act's Cloud WAN and Network Firewall reads ([#4](https://github.com/act-security/terraform-aws-act/issues/4)) ([9abac8a](https://github.com/act-security/terraform-aws-act/commit/9abac8a93d76bb68263bfd71934df0cec2494c59))

## 0.1.0 (2026-11-16)


### Features

* create the AWS role and StackSet Act needs to read an account or organization ([#1](https://github.com/act-security/terraform-aws-act/issues/1)) ([65a126f](https://github.com/act-security/terraform-aws-act/commit/65a126ff2249df97b059cd5fd9c2848379e7dc79))
* grant CloudTrail logs and AI services as permission groups, as Act's console does ([#3](https://github.com/act-security/terraform-aws-act/issues/3)) ([cb9b26f](https://github.com/act-security/terraform-aws-act/commit/cb9b26f267bcd72c1c61cbd0c53a50289f369a6f))
