# Application Notes

This is a holding area for notes and ideas about the design for the Widdershins application. It is not intended to be a complete or final design document, but rather a place to capture thoughts and concepts as they evolve.

## Inbox receive and process
 
 The inbox is divided into web workers and background workers. Web workers handle incoming requests and background workers process the activities in the inbox.

```
Remote ActivityPub Server
          |
          v
    POST /inbox
          |
          v
  Basic HTTP validation
          |
          v
  Durable inbound queue
          |
          +----> HTTP 202 Accepted
          |
          v
    Background Worker
          |
          +--> Permissions filter (e.g. blocklists, domain allowlists)
          |
          +--> Verify signature / authorization
          |
          +--> Parse and validate Activity
          |
          +--> Deduplicate
          |
          +--> Update local objects
          |
          +--> Update recipient timelines
          |
          +--> Generate notifications
```

---

## Outbox process

The fedimail service also has both web workers and background workers. Web workers handle message submissions while background workers handle delivery.

```
Local User Publishes Activity
             |
             v
      Save Activity
             |
             v
     Determine Recipients
             |
             v
      Delivery Planner
             |
             v
    Durable Delivery Queue
             |
       +-----+-----+
       |     |     |
       v     v     v
     Worker Worker Worker
       |     |     |
       v     v     v
    Remote ActivityPub Servers
```

```
                  PUBLISHING APPLICATION
                           |
                           | Submit delivery job
                           v
                  DELIVERY SERVICE
                           |
                   Durable spool
                           |
                    Job scheduler
                           |
                 Transport adapters
                           |
              +------------+------------+
              |            |            |
              v            v            v
          ActivityPub     Email       Webhooks
              |            |            |
              v            v            v
          HTTP POST       SMTP        HTTP POST
```
