# Bookmark API Test URLs

## 1. Login as attendee (Ananya) to get JWT token
```bash
curl -s -X POST "http://localhost:3000/api/v1/auth/login" \
  -H "Content-Type: application/json" \
  -d '{"email": "ananya@example.com", "password": "password123"}'
```

## 2. Login as organizer (Priya) to get JWT token
```bash
curl -s -X POST "http://localhost:3000/api/v1/auth/login" \
  -H "Content-Type: application/json" \
  -d '{"email": "priya@eventnest.dev", "password": "password123"}'
```

## 3. List my bookmarks (attendee)
```bash
curl -s -X GET "http://localhost:3000/api/v1/bookmarks" \
  -H "Authorization: Bearer <ATTENDEE_TOKEN>"
```

## 4. Bookmark an event (attendee bookmarks event ID 3 - workshop by organizer2)
```bash
curl -s -X POST "http://localhost:3000/api/v1/events/3/bookmark" \
  -H "Authorization: Bearer <ATTENDEE_TOKEN>"
```

## 5. Duplicate bookmark - should return 422 error
```bash
curl -s -X POST "http://localhost:3000/api/v1/events/1/bookmark" \
  -H "Authorization: Bearer <ATTENDEE_TOKEN>"
```

## 6. Remove a bookmark (attendee removes bookmark on event ID 3)
```bash
curl -s -X DELETE "http://localhost:3000/api/v1/events/3/bookmark" \
  -H "Authorization: Bearer <ATTENDEE_TOKEN>"
```

## 7. Remove non-existent bookmark - should return 404
```bash
curl -s -X DELETE "http://localhost:3000/api/v1/events/999/bookmark" \
  -H "Authorization: Bearer <ATTENDEE_TOKEN>"
```

## 8. Bookmark count for organizer's own event (Priya owns events 1 & 2)
```bash
curl -s -X GET "http://localhost:3000/api/v1/events/1/bookmark/count" \
  -H "Authorization: Bearer <ORGANIZER_TOKEN>"
```

## 9. Bookmark count - organizer tries another organizer's event - should return 403
```bash
curl -s -X GET "http://localhost:3000/api/v1/events/3/bookmark/count" \
  -H "Authorization: Bearer <ORGANIZER_TOKEN>"
```

## 10. Organizer tries to bookmark - should return 403
```bash
curl -s -X POST "http://localhost:3000/api/v1/events/1/bookmark" \
  -H "Authorization: Bearer <ORGANIZER_TOKEN>"
```

## 11. Attendee tries to view bookmark count - should return 403
```bash
curl -s -X GET "http://localhost:3000/api/v1/events/1/bookmark/count" \
  -H "Authorization: Bearer <ATTENDEE_TOKEN>"
```

## 12. Unauthenticated request - should return 401
```bash
curl -s -X POST "http://localhost:3000/api/v1/events/1/bookmark"
```
