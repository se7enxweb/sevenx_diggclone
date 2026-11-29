# Build your own agent for digg.one

A member can let their own scripts and AI agents act on digg.one as that member. The agent reads stories and
categories, posts stories, and diggs or undiggs, with the member's own rights and nothing more. It uses a personal
API key, not the member's password.

## 1. Make a key

1. Sign in and open **account → My account** (`/user/edit`).
2. In the **API keys** card, choose **Manage my API keys** (`/apikey/list`).
3. Give the key a name, tick the scopes the agent needs, pick a lifetime and choose **Make the key**.
4. Copy the key (`expk_...`). It is shown **once**. Keep it secret, like a password.

| Scope | Lets the key | The member's own policy behind it |
|---|---|---|
| `read` | list categories and stories | `content/read` |
| `publish` | post a story | `content/create` (the categories a member may post in) |
| `vote` | digg and undigg | `contextual/read` (the web vote) |

A key never gets more than its member. When the member loses a right, every key loses it at the same moment.
Revoke a key on `/apikey/list` at any time. The next call with it answers `401`.

## 2. Call the API

Send the key in the `Authorization` header with the `Bearer` scheme. All routes answer JSON.

```bash
export DIGG_KEY=expk_...

# the categories a story can be posted in (canSubmit: whether you may post there)
curl -s -H "Authorization: Bearer $DIGG_KEY" https://digg.one/api/digg/v1/categories

# the newest stories, all categories or one (limit 1-50, offset)
curl -s -H "Authorization: Bearer $DIGG_KEY" "https://digg.one/api/digg/v1/stories?limit=10"
curl -s -H "Authorization: Bearer $DIGG_KEY" "https://digg.one/api/digg/v1/stories?category=apps&limit=10"

# post a story (form fields or a JSON body)
curl -s -H "Authorization: Bearer $DIGG_KEY" -H "Content-Type: application/json" \
     -d '{"title":"A story worth reading","url":"https://example.org/story","category":"apps","description":"Why it matters."}' \
     https://digg.one/api/digg/v1/story/submit

# digg a story, and take the digg back (objectId from the stories list)
curl -s -X POST -H "Authorization: Bearer $DIGG_KEY" https://digg.one/api/digg/v1/story/105491/digg
curl -s -X POST -H "Authorization: Bearer $DIGG_KEY" https://digg.one/api/digg/v1/story/105491/undigg
```

| Method | Route | Scope | Answer |
|---|---|---|---|
| GET | `/api/digg/v1/categories` | read | `{"categories":[{"identifier","name","nodeId","url","canSubmit"}]}` |
| GET | `/api/digg/v1/stories?category=&limit=&offset=` | read | `{"stories":[{"objectId","nodeId","class","title","link","url","category","published"}]}` |
| POST | `/api/digg/v1/story/submit` | publish | `201 {"message":"Created","objectId","status":"published" or "pending"}`, `400` with `fields` for invalid input, `403` for a category you may not post in |
| POST | `/api/digg/v1/story/:objectId/digg` | vote | `{"objectId","vote":"digg","diggs":{"digg":n,"undigg":n}}` |
| POST | `/api/digg/v1/story/:objectId/undigg` | vote | `{"objectId","vote":"undigg","diggs":{...}}` |

Rules are the same as on the web pages:

- **Posting:** title (3 to 255 characters), an `http` or `https` address, a category from `/categories` and a
  description (up to 5000 characters). The story goes through the same publishing workflows as the web form, so it
  can come back as `pending` until it is approved.
- **Voting:** the web vote itself runs. Each member has one vote per story; undigg changes it to "undigg". The
  story's pages are refreshed in the same way as for a web vote.
- **Limits:** calls are rate-limited per key, and the request shield applies to the API as it does to the site.

Errors: `401` means no key, or a key that is wrong, revoked or expired. `403` with `insufficient_scope` means the key
lacks the scope, or its member lacks the right behind it. `404` means not found or not readable.

## 3. For the site's administrators

- **Routes:** `classes/rest/sevenxdiggrestprovider.php`; actions in `classes/rest/sevenxdiggrestcontroller.php`.
- **Registration and scopes:** the live installation's `settings/override/rest.ini.append.php` (live only;
  clone.digg.one has its own settings).

  ```ini
  [ApiProvider]
  ProviderClass[digg]=sevenxDiggRestProvider

  [ApiKeySettings]
  Scopes[vote]=contextual/read
  ScopeNames[vote]=Digg and undigg stories
  RouteScopes[sevenxDiggRestController_submit]=publish
  RouteScopes[sevenxDiggRestController_digg]=vote
  RouteScopes[sevenxDiggRestController_undigg]=vote
  # the old generic create route creates without the member's limitations: closed to members' keys
  Scopes[legacy_create]=content/create
  RouteScopes[ezp7xRestContentController_CreateContentNode]=legacy_create
  ```

- **Members' keys:** the Member role has `apikey/create` with the Scope limitation `read, publish, vote`.
- **Request shield:** `/apikey/**` and `/mailpreferences/**` are in the `EXP-POST` allow list, so their forms can
  post.
