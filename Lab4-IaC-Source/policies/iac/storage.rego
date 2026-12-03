package lab3

import rego.v1

default allow := false

allow if {
    is_array(input.resource_changes)
    count(deny) == 0
}

resources contains r if {
    some r in input.resource_changes
    r.mode == "managed"
    r.change.after != null
}

deny contains "INVALID_PLAN: Missing resource_changes" if {
    not is_array(input.resource_changes)
}

deny contains msg if {
    some bucket in resources
    bucket.type == "aws_s3_bucket"
    not cmk_enabled(bucket.change.after.bucket)
    msg := sprintf(
        "CMK_REQUIRED: %s requires customer-managed KMS encryption",
        [bucket.address]
    )
}

deny contains msg if {
    some bucket in resources
    bucket.type == "aws_s3_bucket"
    not public_access_blocked(bucket.change.after.bucket)
    msg := sprintf(
        "PUBLIC_ACCESS_BLOCK_REQUIRED: %s requires all four protections",
        [bucket.address]
    )
}

cmk_enabled(bucket_name) if {
    is_string(bucket_name)
    bucket_name != ""
    some r in resources
    r.type == "aws_s3_bucket_server_side_encryption_configuration"
    r.change.after.bucket == bucket_name
    some rule in r.change.after.rule
    some config in rule.apply_server_side_encryption_by_default
    config.sse_algorithm == "aws:kms"
    is_string(config.kms_master_key_id)
    startswith(config.kms_master_key_id, "arn:aws:kms:")
    contains(config.kms_master_key_id, ":key/")
}

public_access_blocked(bucket_name) if {
    is_string(bucket_name)
    bucket_name != ""
    some r in resources
    r.type == "aws_s3_bucket_public_access_block"
    r.change.after.bucket == bucket_name
    r.change.after.block_public_acls == true
    r.change.after.block_public_policy == true
    r.change.after.ignore_public_acls == true
    r.change.after.restrict_public_buckets == true
}
