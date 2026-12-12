# Business process explanation

This document explains the CDADS swimlane diagram (`courier-dispatch-system.png`) in plain language. It follows the order in which things happen.

![CDADS swimlane diagram](courier-dispatch-system.png)

Interactive version: [open in draw.io](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=classic&highlight=0000ff&edit=_blank&layers=1&nav=1&title=courier-dispatch-system.drawio&dark=auto#R7V1rd6K6Gv41rDXzwS4CXj+qtd1zVjvt0U6nc77MipAqUyRuiLWdX38SSLhXERWB2rUvEgKE5HmfvLcESR0u3p4NE0nqSJL7kiKzf9ShbsCZDRf0wIILevJSUpR7OEMNQH/QUkP3ypTrm8fWSH1Yd3THfLledwfzMasRvpu45+Lt2obL+S3WkUlL9DfvFkDtKt5N9XevpKv0vIKZLZ4DgoKJ8Zc3CMi8dGXoyIlUJBibxFhGCzVsWUgjkTJo23gdrfaMzehTl/TFEwUTDZrJ0p+GTub8LVpyUP4PMmZz8WQg8zMLKCrzAmcOdbwOFSX7UfSmjTH58HTQ5UNkmqHx4s+RlKvdr/Vf00YW2f92V0OkTab/a07R3ztr+PSfqdX/2VCTz+CPdci76G9nbSxMaNGjgfg5xLaFbDaOgJZqc8PUb+A7XrF7OARqL+JoYCOHAuhePADEim4hg6XMbk2gTTjY2BsM5tg2/mKLQJPXCAom7BH8bl5zX6G54s0d4pVtIJsB3HCWkGhz9jrvDkELXhfZBL2F3nZzX4bkCeEFIvY7PZ6HAKYAMTDrAI490PLK+IO6vAqXOaXDjyEXhpl/72ztCVo1pjIGrRkdrWizQCfZqqa8U6OgSZBtQYIGeGXpTlb0ibbRmqFO24ZYt7YL2sNgu5nE9iYZ2AXwCawmQbhyCH1vu0DExQdXVDkewlKbsaUVVYHU02R9/fff3u/2H+OfH7frYcf8Bhptr7lIT0xQWzDGsehQatLQhgc0E1hkz5rwQ2yTOZ5hC5qjoHRgs45EOifJoM4NxkuO1z+IkHeOV7gimJEpWZj8rI6e4cokN3CKzAEl1pl7xyE2sU1reLPxwGRn76GuG9bMfZQiN33gU3GYIbLhvVoJAckpBTYyITFeo92fhvBss+ShAZKVc1LG2TSp/sR6ej03CJosoQuUNVXhoqNFdZYl+mY5VAfz2cjGL0iMl8nks6FD++WLpKiy+ycp9E3VNrhS2uArvYJqoGZ6/Sv3z6s/HPZ6V1df0+hNUtomm92f6XRMzzxDjur2vyumJg0eka1DCwYFkZcVhezqhuPCknU9UJdvbtXgovaM/X/C6JbWCUhVthBFPB15+i9Vbykg2Kh7baJj6jXLu/g4DNxLEh9oR5lPqMt8clU30PFpwNrKDdaAcsB2wJ4aPKvpwiB0opGxrXtqISLQMJ0v94b2slq6WJcvbbzEz89fTw0iHzXpIAKb1MbToKhTDIp45XtkG/SFkc2LGZOJ6ZHPbNnIjf2Vgtyk1mA4HvUfRlLr8kP0ecW68RovKqaN39Ganr7j8kPVQSpKW9pKiyPNPYb8dHeWH/+S8shPL69OKeyWbTplq6Y6Zbd+OmXqOGedpo9ix05cv8mXOxtqrvmnQwKn0EFfCzRsmzFXiiIUrRNbtvFmVNq0BSAvDwl+2cZD3ZrykJhi6kREmwYwMyCCgc6m25XDXniEpkFZDvkWg+N2UxsuWKu9/9ISE2t0rLBVqMGQpvCI4EbM3+YbDK2ywUiw+fGYRkhksVSD3gzyFPr9i93qosWPLkWcwz14FwcWHYqn8EHoKnYYXOYeieuKoLVmPVkMcCcuj07CqYCInEThRvzG0OWORRQRlElmFv2t0Rsyi3XA+MDQoNnnJxaGrnvgYyEx3hQ2vktsWMTtstaA2YXqwLDm1PQlD+hNhNH2x0CIY7/jwzFWKgD4PeULpdXrRSnqUMrcPeu00J3w87NDIV4pNUzJbQ6WmxwLICylhgZh6ouq0fyK3RlMgKxWDPYLOcVQWEO+aKqyGuGwDUrW5+MwwTA5DAV7jhfTlZMnChY1IioW4foWjk+8MgtEUq8+9rB6Vog1dZZFmhq+T4Q/RiRciQCXGPfyMCXIGo9NUenyx2MPjb3tsGp+AKuRRXunH/jt/9DpAn3suS8KR7FAqR8aLS+QVPXYaplSV/eYqnwStUz5HP4xSnWUIiSWgrF2B8ULBspUb8GhScxTS0vGNDGiaaqdi9K5x0Qb82hP54C6dA6oH1iEOrHgm3B/+TJUPgk6uoNZzGlVm6wLnIPzmb0Cy7G0jY7avYgHMjzFg19YJfNY7ZzhmVeXbNdTdRQDdmrVMc+Elmmq9Cat/67cNF2Zr9BxJF9NlJ8xmwjhKzRMXqLbLKu3UA2yowh1MLsO2SpfRpnaLgeaijJEPBOEoYnbIJejm2+Po/G30SSEsGQIHzoOc2L7eCw91jrlyyFv52euGlkrUU3dWUJrL2RTC2Y8eqD4fYzZMN6dE3ZBmrkwtQ9r7Bz4FYNFmpeQwHyvWIRFlC6mcZtIKf2c0M3vnDrL6Y6ehvpI6aW/tCrpo6imoPq1yjulAuFIPmIOiAiMFZwh52e7BQluv6Rwftvpst08t1b9TEuwRwy0cGvg0EoGNLUVHR3XwDQoUqXwalGZ0ClKSjMMVkvdu4gZElQJG0925b1yxDdAs4zs1jw+u51kyZPPbkAqXS4v6Byb3Xbx9/ZtG76H7sNzxXa6S9DamO84sWS2LQqyOoh3fUC3l+sBrmx5XVEFtzUQSW75E6eVdK2j2nmH3+8OR/db0g5bqtI5jATWJNGwgGzpE88lZdSUaxqEAUJZ2oPgaplYzdzoBTGc2uxEF4c0zqtD0tio0qnVPyGL1YR8S/QnfEdeynNRlpMQ6vRcZtAq30YrAHyyuJ7OYMGGDdoW4yg/vte/GY0fQrG9chvhHbl8UBJLiI6pOHXOilOsR7o1VZxA1j2gqk1MP4Rb8H40vrob3/a/D0e/b+6uJZG+coo8ghyE5O+UXCYI5Y9P1n7nxAN7xb1FQQzGNtaQ47jAXSxNRFAZ3NwZdlaMA7pXvng72HlCrWXAfb/g+o/7ywLS+I8XM39wA0xljZhnSfavREBJOUvavpJWzIKZA0ta3/TsxLKnpmQRNCUmaGU0GpWUr0WcBe0TTGlBsiYdkwW0tIrPanFhO61BlCpCWV19R9n085J/N+Wkn69ob9q5bjfX/z67fCaaUeldPntZdaV2pT01txTwBnF9Mv370ZPEssyd+RRDpiaItUaa61LzM8IMtn/QiR03wvZNt3O75YtJ9LLyVBJPNVIJzss/djaSQ+JYxQUgmwW1hP6oXu4NbJKSW/K1xMjS++wrg7RIM9kaP80rvDLMDZ8kOUY2A2ipzcPoMEfNmGyo8YlG6EAHyphs+F9gLOwBymEf4CuK+91/x5TPHUZMVuI72XgR2hz7I2TvhLg+UtktGUAr954Mgh637slwEh4Nh8NbqrRDQNw9CutbBUXJvc2BP0WmekOVo4vRDs1aaqd1AU7AW6cW515KMDnHZ20zfOVTOMYK85I0W1FfVq8XhdDG78pmGfZjbAebZT3jxoHcyq5iS/FzspHf6TXdvl+MdHbs1Gc94xhpBnp1v0zi7V2yQG5TpMQKxqWhvbBq7POGMpkjt8O0F4asEqR41ML15ZsceZB4dn7tGCOrkesryA+ZEEhW6Z8XYqkjVP+gh6X1jGWQYqquRMQYyOXb2hlk+vLZfuoJn43P+kmoR45u551qWkjZb+GzKCh+hrSncngfjwwTnbt8I7hOfIE5dJ8KKiflZDWlAFY7W13xXpfrymqf2OziGpsjJUwpj8+8Qm3lEDpMdkU5DJQvZgnSPiT0WUC361TKQep+3aXas6laxuVJKamvZ1v/bOsfzNb/TeALsvJ1QlmN/TIKsiJnUItFrGj7Gmf5xApwU+3uogKfKqgLqvMxYbeOjZkYJ2qIuCZl7fkt1lH0Lu5Z3YAzGy74CX4BpWrklfwf)

## 1. Purpose

The diagram describes one delivery from the moment a customer needs it until the system has recorded how it went. Its job is to make three things clear before the database is built:
- who takes part (the lanes),
- what each person or system does (the steps),
- which table is read or changed at each step (the tags).

## 2. The four lanes

| Lane | Role in the process |
|---|---|
| **Customer** | Asks for a delivery by giving the pickup and drop-off locations. |
| **System (Oracle database)** | Validates the order, stores it, finds an available courier, assigns the delivery, and later calculates the final time, delay alerts and courier performance. |
| **Dispatcher** | Watches the active deliveries on the APEX dashboard. |
| **Courier** | Picks up the package, delivers it, and updates the status at each stage. |

## 3. Step-by-step flow

### A. Order intake (Customer and System)

1. **Start:** the customer needs a delivery.
2. The customer **submits the order details** (pickup and drop-off). `[CREATE] New Order Record`
3. The system **validates the order and the location**.
4. Decision **Is the order valid?**
   - **No:** the order is rejected and the process ends.
   - **Yes:** it continues.
5. The system **inserts the new record into the order table**. `[CREATE] New Order Record`

### B. Courier assignment (System)

6. The system **queries the COURIERS table for an available driver**. `[RETRIEVE] Courier Data`
7. The system **inserts a record into the DELIVERIES table and assigns the courier**. `[CREATE] Delivery Record`

From here the process splits in two: the dispatcher can follow the delivery, and the courier starts working.

### C. Monitoring (Dispatcher)

8. The dispatcher **monitors the APEX dashboard for active deliveries**. `[RETRIEVE] Dashboard Data`. The dispatcher only reads data here; no step is waiting for the dispatcher.

### D. Delivery (Courier)

9. The courier **receives the assignment and picks up the package**.
10. The courier **updates the system status to "Pickup"**. `[UPDATE] Delivery Status and Timestamp`
11. The courier **delivers the package to the customer**.
12. The courier **updates the system status to "Delivered"**. `[UPDATE] Delivery Status and Time_taken`

### E. Closing the delivery (System)

13. The system **calculates the final delivery time and updates DELIVERIES**. `[UPDATE] Delivery Time`
14. Decision **Was the delivery delayed?**
    - **Yes:** the system **inserts a delay warning into the ALERTS table** `[CREATE] Alert Record`, then updates the courier's performance.
    - **No:** it goes straight to the performance update.
15. The system **updates PERFORMANCE_LOG for the courier**. `[UPDATE] Courier Performance`
16. **End:** process complete.

## 4. Database operations at a glance

| Table | Create | Retrieve | Update |
|---|---|---|---|
| ORDERS | Steps 2 and 5 | | |
| COURIERS | | Step 6 | |
| DELIVERIES | Step 7 | | Steps 10, 12 and 13 |
| ALERTS | Step 14 (when delayed) | | |
| PERFORMANCE_LOG | | | Step 15 |

The dashboard in step 8 reads delivery data for display only.

## 5. How the process connects to the project plan

The Phase 0 proposal plans PL/SQL features that support these steps:

| Diagram step | Supported by (from the proposal) |
|---|---|
| Validate order and location | Custom exception `e_invalid_location` |
| Find a courier and assign the delivery | `prc_assign_courier`, and a trigger that blocks inactive couriers |
| Monitor active deliveries | Oracle APEX Dispatcher Control Center |
| Delay warning | `prc_generate_delay_alerts`, run nightly by DBMS_SCHEDULER |
| Courier performance | `func_get_courier_score` and the `PERFORMANCE_LOG` table |

## 6. Notes

- The diagram covers the normal path and the two exits that matter to the business: a rejected order and a delayed delivery.
- The tables named in the tags are the five tables planned in the proposal, which Phase II then designs in 3NF.
