# Sankalp

Personal static website for **Mayur** — name, photo gallery, and YouTube link — hosted on Amazon S3.

## Local preview

Open `index.html` in a browser, or serve the folder with any static file server.

## Customize

| What | Where |
|------|--------|
| Name / copy | `index.html` |
| Images | Replace files in `images/` (keep the same filenames, or update `src` in HTML) |
| YouTube URL | Update both links in `index.html` |

## Deploy (AWS CLI, profile `mayur`)

```bash
aws s3 sync . s3://BUCKET_NAME --profile mayur --exclude ".git/*" --exclude "README.md"
```

Website endpoint (eu-west-1):

```
http://BUCKET_NAME.s3-website-eu-west-1.amazonaws.com
```
