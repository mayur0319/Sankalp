# Deploy static site to S3 using AWS profile "mayur"
# Usage: .\deploy.ps1 -BucketName "your-unique-bucket-name"

param(
  [Parameter(Mandatory = $true)]
  [string]$BucketName,

  [string]$Region = "eu-west-1",
  [string]$Profile = "mayur"
)

$ErrorActionPreference = "Stop"

Write-Host "Creating bucket s3://$BucketName in $Region ..."
if ($Region -eq "us-east-1") {
  aws s3api create-bucket --bucket $BucketName --region $Region --profile $Profile
} else {
  aws s3api create-bucket `
    --bucket $BucketName `
    --region $Region `
    --create-bucket-configuration LocationConstraint=$Region `
    --profile $Profile
}

Write-Host "Allowing public bucket policies ..."
aws s3api put-public-access-block `
  --bucket $BucketName `
  --public-access-block-configuration "BlockPublicAcls=false,IgnorePublicAcls=false,BlockPublicPolicy=false,RestrictPublicBuckets=false" `
  --profile $Profile

$policy = @"
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "PublicReadGetObject",
      "Effect": "Allow",
      "Principal": "*",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::$BucketName/*"
    }
  ]
}
"@
$policyPath = Join-Path $PSScriptRoot "bucket-policy.json"
$policy | Out-File -Encoding ascii -FilePath $policyPath
aws s3api put-bucket-policy --bucket $BucketName --policy "file://$policyPath" --profile $Profile
Remove-Item $policyPath -Force

Write-Host "Enabling static website hosting ..."
aws s3 website "s3://$BucketName/" --index-document index.html --error-document index.html --profile $Profile

Write-Host "Uploading site files ..."
aws s3 sync $PSScriptRoot "s3://$BucketName" `
  --profile $Profile `
  --exclude ".git/*" `
  --exclude "README.md" `
  --exclude "deploy.ps1" `
  --exclude "bucket-policy.json"

$endpoint = "http://$BucketName.s3-website-$Region.amazonaws.com"
Write-Host ""
Write-Host "Done. Open: $endpoint"
