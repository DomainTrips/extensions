## Summary

Adds DomainTrips (https://domaintrips.com), an API for domain, DNS, email, network, security and website checks. App integration request: #23059

The app file uses an API key from `this.$auth.api_key`, sent in the `X-API-Key` header to `https://api.domaintrips.com/v1`. Every action is a `POST /v1/tools/{tool}` call and returns the full answer, including `credits.charged` and `credits.remaining`.

New actions:

- Lookup WHOIS
- Lookup DNS Records
- Check SSL Certificate
- Check Security Headers
- Check Email Authentication (SPF, DKIM and DMARC)
- Lookup IP Address
- Check Blacklist
- Take Website Screenshot (saves the image to `/tmp` and returns the file path)
- Check Redirects
- Detect Tech Stack

## Checklist
Please check the following items before your PR can be reviewed:

### Versioning
- [x] All components updated in this PR had their version updated (`0.0.1` for new ones)
- [x] The app updated in this PR had its `package.json`'s version updated

### New app
If this is a new app, please submit [an app integration request](https://github.com/PipedreamHQ/pipedream/issues/new?template=app---service-integration.md) - the PR will only be reviewed after the app is integrated.
- [ ] The app updated in this PR is already integrated

### CodeRabbit review
After the PR is opened, and if new changes are pushed, CodeRabbit will automatically review it. Do not 'mark as resolved' CodeRabbit's comments, but reply to them instead, whether you agree (and update the PR accordingly) or disagree.
- [x] I have addressed or acknowledged all of CodeRabbit's review comments
