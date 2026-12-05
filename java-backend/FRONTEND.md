# Java API (optional)

If you want to use the Java backend, have Streamlit call `http://localhost:8081/api` from Python, for example with `requests.get("http://localhost:8081/api/games", timeout=5)`. The frontend pages can stay the same. See [the setup notes](../README.md) to start Java locally.

For the demo, load the user list and let the user pick Alex, Bella, or Chris. Use that user's `userId` in the library and stats URLs.

| Method | URL | What comes back |
|---|---|---|
| GET | `/api/health` | `{"status":"UP","database":"UP"}` when the database is reachable |
| GET | `/api/users` | Array of `{userId, username}` |
| GET | `/api/platforms` | Array of `{platformId, platformName}` |
| GET | `/api/games` | Array of game versions with `gamePlatformId`, `gameId`, `gameName`, `genre`, `platformId`, and `platformName` |
| GET | `/api/users/{userId}/library` | Array of library entries |
| POST | `/api/users/{userId}/library` | `201` and the new library entry |
| PUT | `/api/users/{userId}/library/{entryId}` | `200` and the updated library entry |
| DELETE | `/api/users/{userId}/library/{entryId}` | `204` with an empty body |
| GET | `/api/users/{userId}/stats` | `userId`, `collectedVersions`, `differentGames`, `totalHours`, `completedEntries`, `completionRatePercent`, and `platformCounts` |

For the game list, try `/api/games?keyword=Sky` or `/api/games?genre=RPG&platformId=1`. All three filters are optional. The library also takes optional `keyword` and `status` filters. Leave a filter out when the UI is set to “All.” Pass query filters in the `params` argument when using `requests`. Name and genre searches are case-sensitive with the demo database settings. Empty lists come back as `[]`.

## Add, edit, and remove a game

Here is an add-to-library example in Python:

```python
import requests

response = requests.post(
    "http://localhost:8081/api/users/1/library",
    json={"gamePlatformId": 5},
    timeout=5,
)
response.raise_for_status()
entry = response.json()
```

Use the catalog item's `gamePlatformId` when adding. Save the returned `entry.entryId` for edit and remove actions. A library entry includes the game version fields from the table above, plus `entryId`, `userId`, `status`, `playtimeHours`, and `rating`. A new entry starts at `Not Started`, with zero hours and a `null` rating.

For **PUT**, send JSON like `{"status":"Playing","playtimeHours":2.5,"rating":8}`. Use one of `Not Started`, `Playing`, `Completed`, or `Dropped`. Hours can be from 0 to 9999999.9, with up to one decimal place. Rating is an integer from 1 to 10 or `null`. For `Not Started`, send zero hours and a `null` rating.

For **DELETE**, send the request to the same entry URL without a body. After a successful add, edit, or delete, reload the library and stats if both are on screen.

## Small UI details

- Each item in `platformCounts` has `platformId`, `platformName`, and `entryCount`. For Alex, the demo starts with 5 collected versions, 4 different games, 35.5 hours, and a completion rate of 20%. A value of `20.0` already means 20%.
- Use `response.status_code` to show errors. `400` means invalid input, `404` means the user or item could not be found, and `409` means that version is already in the library. The error body currently uses Spring Boot's default format.
