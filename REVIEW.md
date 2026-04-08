```bash

ISSUE 1 - Any domain can access our server or api.
Type: Security critical
File: cors.rb
description: Any server can able to access our repo/server, we can provide valid domain in cors file.
solution - we can add domain in cors.rb file.
```

```bash
ISSUE 2 - SQL injection in event search.
Type: Security
File: events_controller.rb
description: User input directly used in sql query, which allo sql injection.

Test:- 
curl -s "http://localhost:3000/api/v1/events?search=tes'"
{"status":500,"error":"Internal Server Error","exception":"#\u003cActiveRecord::StatementInvalid:\"PG::AmbiguousFunction: ERROR:  operator is not unique: unknown % unknown\\nLINE 1: ...026-04-08 17:36:53.094558') AND (title LIKE '%tes'%' OR desc...\\n                                                             ^\\nHINT:  Could not choose a best candidate operator. You might need to add explicit type casts.\\n\"\u003e","traces":{"Application Trace":[],"Framework Trace":[],"Full Trace":[]}}


will Get output - curl -s "http://localhost:3000/api/v1/events?search=tes"
```


```bash
ISSUE 3 - Authorization is not available on event update and delete.
Type: Security
File: events_controller.rb
description- Any user can update the any event.
solution- we need to find data vai a current user.
```

```bash
ISSUE 4 - Authorization is not available on order Acesss.
Type: Security 
File: orders_controller.rb
description - Any user can access the all orders.
solution - we need to find data vai a current user.
Test- curl -s -X POST "http://localhost:3000/api/v1/auth/login" \
    -H "Content-type: application/json" \
    -d '{ "email": "rahul@eventnest.dev",  "password": "password123"}'

    curl -s "http://localhost:3000/api/v1/orders" \
     -H "Authorization: Bearer eyJhbGciOiJIUzI1NiJ9.eyJ1c2VyX2lkIjoyNSwiZXhwIjoxNzc1NzU3OTUyfQ.Yc2c6FH_yY7uaJb-i3tXYUFZsAP-XNlCrmxv_a1aOyg"
```

```bash
ISSUE 5 - N+1 Query problem  
Type: performance
File: Events and orders controller
description- There are too many n+1 queries problem available.
solution - we need to user includes or preload as requirments.
```

```bash
ISSUE 6 - we need to handle exception on ticket_tiers controller.
Type: performance
File: ticket_tiers_controller.rb
description:- we need to handle exception on when find the data of event in ticket_tiers actions.
```


```bash
ISSUE 7 - SQL injection in event controller vai sort_by parameter
Type: Security 
File: events_controller.rb
description - User input is directly passed into order(), which can lead to sql injection.
```

```bash
ISSUE 8 - we can use serializer on json response.
```

