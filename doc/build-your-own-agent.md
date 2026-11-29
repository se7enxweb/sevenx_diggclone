# Build your own bot for digg.one

You can write a small program (a "bot" or "agent") that uses digg.one for you. It works with your account and
your rights. It can never do more than you can do yourself.

## What your bot can do

- Read the list of categories.
- Read the newest stories.
- Post a new story.
- Digg a story.
- Undigg a story (take your digg back).

## Step 1: Get your key

A key is a secret code. Your bot sends it with every call, so digg.one knows the bot works for you.

**1.** Sign in on digg.one.

**2.** Open **account**, then **My account** ([/user/edit](https://digg.one/user/edit)).

**3.** In the **API keys** box, click **Manage my API keys** ([/apikey/list](https://digg.one/apikey/list)).

![Your account page (/user/edit) with the API keys box](images/01-account-api-card.png)

**4.** Type a name for your key, like "my news bot". The name helps you remember which bot uses which key.

**5.** Pick what the key may do. Tick only what your bot needs:

- **read** reads categories and stories.
- **publish** posts stories.
- **vote** diggs and undiggs.

**6.** Pick how long the key lives (for example 90 days). After that it stops working, and you make a new one.

**7.** Click **Make the key**.

![Make a key: type a name and tick the boxes your bot needs](images/03-make-a-key.png)

**8.** Copy the key right away. It starts with **expk_**. You see it only once. Click **Copy key**, or select it.

![Your new key is shown only once. Copy it now. (Here the key is hidden with X's.)](images/04-key-shown-once.png)

You can have up to 10 keys. The list shows each key, what it may do, when it was last used, and when it ends.

![Your API keys (/apikey/list): each key, what it may do, and a Revoke button](images/02-api-key-list.png)

Keep your key secret, like a password. Never put it in your code or on a web page. Put it in an environment
variable called **DIGG_API_KEY**:

```
export DIGG_API_KEY=expk_YOUR_KEY
```

To stop a key, open [/apikey/list](https://digg.one/apikey/list), click **Revoke** next to it, then **Revoke the
key**. From then on, every call with that key gets the answer 401. Do this at once if a key leaks.

![Revoke a key: every program that uses it stops at once](images/05-revoke-a-key.png)

## Step 2: Your first call

Type this in a terminal:

```
curl -H "Authorization: Bearer $DIGG_API_KEY" "https://digg.one/api/digg/v1/stories?limit=1"
```

You get back the newest story:

```
{
  "stories": [
    {
      "objectId": 12345,
      "nodeId": 23456,
      "class": "story",
      "title": "A story title",
      "link": "https://example.org/the-story",
      "url": "https://digg.one/c/worldnews/a-story-title",
      "category": "worldnews",
      "published": "2026-11-29T06:16:25-08:00"
    }
  ],
  "limit": 1,
  "offset": 0
}
```

That is it. Your key works.

If you get 401 instead, the key is wrong, revoked or expired, or DIGG_API_KEY is empty. Try **echo $DIGG_API_KEY**
to see it.

Answers may also have a part called **debug**. Your bot can skip it.

![A bot run in a terminal: the newest stories, then a posted story](images/06-bot-in-a-terminal.png)

## Every call, one by one

All calls start with **https://digg.one/api/digg/v1**. Every call needs the header
**Authorization: Bearer** and your key. Answers are JSON.

### List the categories

- **Call:** GET /api/digg/v1/categories
- **Key needs:** read
- **You send:** nothing

```
curl -H "Authorization: Bearer $DIGG_API_KEY" https://digg.one/api/digg/v1/categories
```

```
{
  "categories": [
    { "identifier": "ads", "name": "ads", "nodeId": 9094, "url": "https://digg.one/c/ads", "canSubmit": true },
    { "identifier": "apple", "name": "apple", "nodeId": 689, "url": "https://digg.one/c/apple", "canSubmit": true }
  ]
}
```

**canSubmit** tells you if you may post a story in that category.

### List the newest stories

- **Call:** GET /api/digg/v1/stories
- **Key needs:** read
- **You can send:** category (like worldnews), limit (1 to 50, normally 20), offset (how many to skip, for the next page)

```
curl -H "Authorization: Bearer $DIGG_API_KEY" "https://digg.one/api/digg/v1/stories?category=worldnews&limit=2"
```

```
{
  "stories": [
    {
      "objectId": 12345,
      "nodeId": 23456,
      "class": "story",
      "title": "A story title",
      "link": "https://example.org/the-story",
      "url": "https://digg.one/c/worldnews/a-story-title",
      "category": "worldnews",
      "published": "2026-11-29T06:16:25-08:00"
    }
  ],
  "limit": 2,
  "offset": 0
}
```

**link** is the page the story points to. **url** is the story on digg.one. You need **objectId** to digg.

### Post a story

- **Call:** POST /api/digg/v1/story/submit
- **Key needs:** publish
- **You send:** title (3 to 255 letters), url (starts with http:// or https://), category (from the category list), description (1 to 5000 letters)

```
curl -H "Authorization: Bearer $DIGG_API_KEY" -H "Content-Type: application/json" \
  -d '{"title":"A story worth reading","url":"https://example.org/a-story","category":"apps","description":"Why it matters."}' \
  https://digg.one/api/digg/v1/story/submit
```

```
{ "message": "Created", "objectId": 12345, "status": "pending" }
```

The answer code is 201. **pending** means a person checks your story before everyone can see it.

If something is missing or wrong, you get 400 and a list of what to fix:

```
{
  "error": "invalid",
  "fields": {
    "title": "A title of 3 to 255 characters is required.",
    "url": "A valid http or https address is required.",
    "description": "A description of 1 to 5000 characters is required.",
    "category": "Unknown category: GET /api/digg/v1/categories lists them."
  }
}
```

If you may not post in that category, you get 403:

```
{ "error": "access_denied", "error_message": "You may not post a story in this category." }
```

### Digg a story

- **Call:** POST /api/digg/v1/story/OBJECT_ID/digg
- **Key needs:** vote
- **You send:** nothing (the objectId goes in the address)

```
curl -X POST -H "Authorization: Bearer $DIGG_API_KEY" https://digg.one/api/digg/v1/story/12345/digg
```

```
{ "objectId": 12345, "vote": "digg", "diggs": { "digg": 4, "undigg": 1 } }
```

You have one vote per story. Digging the same story again changes nothing. **diggs.digg** is the number of diggs
the story shows.

### Undigg a story

- **Call:** POST /api/digg/v1/story/OBJECT_ID/undigg
- **Key needs:** vote
- **You send:** nothing

```
curl -X POST -H "Authorization: Bearer $DIGG_API_KEY" https://digg.one/api/digg/v1/story/12345/undigg
```

```
{ "objectId": 12345, "vote": "undigg", "diggs": { "digg": 3, "undigg": 2 } }
```

## When something goes wrong

| Code | What it means | What to do |
|---|---|---|
| 400 | Something you sent is missing or wrong. The answer lists it under "fields". | Fix it and try again. |
| 401 | No key, a wrong key, or a revoked or expired key. The answer is empty or says "invalid_token". | Check DIGG_API_KEY, or make a new key. |
| 403 | "insufficient_scope": your key may not do this. Or "access_denied": you may not do this. | Make a key with the right boxes ticked. |
| 404 | "not_found": there is no such story, or you may not see it. | Check the objectId. |
| 405 | Wrong method, like GET on a POST call. | Use POST for submit, digg and undigg. |
| 429 | Too fast. The answer says "challenge". | Wait one minute, then go on more slowly. |

## Complete bots to copy

Each one reads your key from DIGG_API_KEY. Never write the key into the code.

### Bash: show the newest stories in a category

Needs curl and jq.

```
#!/usr/bin/env bash
# Show the newest stories in one category.
# Use: DIGG_API_KEY=expk_... ./newest.sh worldnews 5
category="${1:-news}"
count="${2:-10}"
curl -s --fail-with-body \
  -H "Authorization: Bearer $DIGG_API_KEY" \
  -A "my-digg-bot/1.0" \
  "https://digg.one/api/digg/v1/stories?category=$category&limit=$count" \
| jq -r '.stories[] | "\(.published)  \(.title)  \(.url)"'
```

### Python 3: digg stories that have a word in the title

Needs the requests package (pip install requests). It waits when it goes too fast.

```
#!/usr/bin/env python3
# Digg every new story whose title has a word in it.
# Use: DIGG_API_KEY=expk_... python3 digg_bot.py linux
import os
import sys
import time

import requests

API = "https://digg.one/api/digg/v1"
WORD = sys.argv[1].lower() if len(sys.argv) > 1 else "linux"
s = requests.Session()
s.headers["Authorization"] = "Bearer " + os.environ["DIGG_API_KEY"]
s.headers["User-Agent"] = "my-digg-bot/1.0"

def call(method, path, **kw):
    """Calls the API. On 429 (too fast) it waits a minute and tries again."""
    for _ in range(5):
        r = s.request(method, API + path, timeout=30, **kw)
        if r.status_code != 429:
            r.raise_for_status()
            return r.json()
        print("Too fast. Waiting 60 seconds...")
        time.sleep(60)
    raise SystemExit("Still too fast. Try again later.")

stories = call("GET", "/stories", params={"limit": 20})["stories"]
for story in stories:
    if WORD in story["title"].lower():
        answer = call("POST", f"/story/{story['objectId']}/digg")
        print("Dugg:", story["title"], "- diggs now:", answer["diggs"]["digg"])
    time.sleep(1)  # be kind: about one call a second
```

### Node.js: post a story

Needs Node.js 18 or newer.

```
// Post a story. Needs Node.js 18 or newer (fetch is built in).
// Use: DIGG_API_KEY=expk_... node submit.mjs
const answer = await fetch("https://digg.one/api/digg/v1/story/submit", {
  method: "POST",
  headers: {
    "Authorization": "Bearer " + process.env.DIGG_API_KEY,
    "Content-Type": "application/json",
    "User-Agent": "my-digg-bot/1.0",
  },
  body: JSON.stringify({
    title: "A story worth reading",
    url: "https://example.org/a-story",
    category: "apps",
    description: "Why this story matters, in a sentence or two.",
  }),
});
const data = await answer.json();
if (answer.status === 201) {
  console.log("Posted! Story", data.objectId, "is", data.status);
} else {
  console.log("Not posted:", answer.status, data);
}
```

### PHP: where may I post, and what is new?

Needs PHP with curl.

```
<?php
// List the categories you may post in, and the newest story.
// Use: DIGG_API_KEY=expk_... php categories.php
function digg( $path )
{
    $c = curl_init( 'https://digg.one/api/digg/v1' . $path );
    curl_setopt_array( $c, array(
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_USERAGENT => 'my-digg-bot/1.0',
        CURLOPT_HTTPHEADER => array( 'Authorization: Bearer ' . getenv( 'DIGG_API_KEY' ) ),
    ) );
    $body = curl_exec( $c );
    $code = curl_getinfo( $c, CURLINFO_HTTP_CODE );
    if ( $code !== 200 )
        exit( "Error $code: $body\n" );
    return json_decode( $body, true );
}

foreach ( digg( '/categories' )['categories'] as $cat )
    if ( $cat['canSubmit'] )
        echo "You may post in: {$cat['identifier']}\n";

$newest = digg( '/stories?limit=1' )['stories'][0];
echo "Newest story: {$newest['title']} ({$newest['url']})\n";
```

## Be a good bot

- **Go slow.** About one call a second is great. digg.one counts all calls from your address. After about 120
  calls in one minute you get 429 for a while. One key may also make at most 120 calls a minute.
- **Say who you are.** Send a User-Agent like "my-digg-bot/1.0".
- **No spam.** Post only real, useful stories. Do not digg the same kind of thing over and over.
- **People check new stories.** A posted story starts as "pending" until it is approved.
- **Your key is you.** Everything your bot does is done by your account. If a key leaks, revoke it right away on
  [/apikey/list](https://digg.one/apikey/list).

## Links

- Your account: [/user/edit](https://digg.one/user/edit)
- Your API keys: [/apikey/list](https://digg.one/apikey/list)
- This guide in the code: [doc/build-your-own-agent.md](https://github.com/se7enxweb/sevenx_diggclone/blob/main/doc/build-your-own-agent.md)

## For the site's administrators

- **Routes:** classes/rest/sevenxdiggrestprovider.php. **Actions:** classes/rest/sevenxdiggrestcontroller.php.
- **Settings:** in the live installation's settings/override/rest.ini.append.php (live only; clone.digg.one has its own settings):

```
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

[sevenxDiggRestController_CacheSettings]
# the answer cache does not key on the query string (category, limit, offset)
ApplicationCache=disabled
```

- **Members' keys:** the Member role has apikey/create with the Scope limitation read, publish, vote.
- **Request shield:** /apikey/** and /mailpreferences/** are in the EXP-POST allow list, so their forms can post.
  The shield's EXP-PACE rule answers 429 with a challenge after about 120 requests a minute from one address.
- **Posting:** a story is checked against the member's own content/create in the category. It is published
  through the same workflows as the web form.
- **Voting:** the API runs the web vote view (sevenx_digg's contextual/collectdigginformation) with the same form
  values, so the rules and cache refreshes are the same as for a web vote.
- **The "debug" part** in answers comes from [DebugSettings] Debug=enabled in that override. It is left on until
  the owner decides.
