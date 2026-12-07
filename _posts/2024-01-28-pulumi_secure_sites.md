---
title: Using Pulumi to Create Secure Sites
description: A walkthrough of a Pulumi script that creates secure HTTPS subdomains.
---
I like creating a dedicated secure site per project I'm working on using AWS. My work flow in the past has been

- push the site content to a new S3 bucket, and configure it for public access
- create a Cloudfront distribution, pointed at the bucket's public URL
- configure Route 53 CNAME to point at the Cloudfront distribution.

This work has been manual, and every time I go to do this I have to re-learn each step.

Recently, I found a way to automate this process using [Pulumi](https://www.pulumi.com/), and I created a [static site recipe](https://github.com/mikerjacobi/pulumi/tree/main/static-site) which spins up a new, properly configured site in just a few commands.

It works by setting some configuration, pointing at the source of the static content, and running `pulumi up` to create the AWS resources. Here's how to use this recipe.

```bash
pulumi new python -y
source venv/bin/activate
pip3 install -r requirements.txt
pulumi config set aws:region us-west-2
pulumi config set aws:profile default

# find this in AWS console for ACM
pulumi config set acm_certificate_arn arn:aws:acm:us-east-1:<acct>:certificate/<cert> --secret

pulumi config set domain jaqobi.com
pulumi config set subdomain miker
pulumi up
```

This assumes that there's already a domain purchased and a certificate was created for it using ACM. When I generated my cert, I made it valid for both **jaqobi.com** and **\*.jaqobi.com**. The wildcard is what makes this possible. The domain config needs to match the one provided by the certificate. It also assumes that the **www** directory contains the site contents.

Running `pulumi up` takes a few minutes while it uploads the content and creates everything. Pulumi configures the S3 bucket ID to be the configured subdomain with some random characters after it. Afterwards, this command will output the URL of the new site, which in my case is https://miker.jaqobi.com.

![Chrome showing the new site at miker.jaqobi.com with a valid certificate and a secure connection](/assets/pulumi_secure_sites/1.png)

I included a script, **deploy.sh**, that redeploys the site content, which is syncing the local www directory to the S3 bucket and invalidating the Cloudfront cache. The invalidation part is important because it allows changes to the site to take immediately.

```bash
aws s3 sync www "s3://$bucket_id" --delete
aws cloudfront create-invalidation --distribution-id $cloudfront_id --paths "/*"
```
