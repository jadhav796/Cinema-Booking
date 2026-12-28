# Build order, from first file to last

## 0. Install
.NET 10 SDK, PostgreSQL 16+, Node.js 22.22.3+ (or 24), then check: `dotnet --version`, `node -v`.

## 1. Create folders and projects
    mkdir cinema-booking && cd cinema-booking
    dotnet new sln -n CinemaBooking
    dotnet new webapi --use-controllers -o src/ShowService
    dotnet new webapi --use-controllers -o src/BookingService
    dotnet new console -o tests/ConcurrencyTest
    dotnet sln add src/ShowService src/BookingService tests/ConcurrencyTest

## 2. Add packages
    dotnet add src/ShowService package Npgsql.EntityFrameworkCore.PostgreSQL
    dotnet add src/ShowService package Microsoft.EntityFrameworkCore.Design
    dotnet add src/BookingService package Npgsql.EntityFrameworkCore.PostgreSQL
    dotnet add src/BookingService package Microsoft.EntityFrameworkCore.Design
    dotnet add src/BookingService package Microsoft.Extensions.Http.Resilience
Delete the sample WeatherForecast files. (The ZIP already has all of this.)

## 3. Show Service (create in this order)
1. `appsettings.json` - port 5001, database, hold minutes.
2. `Data/ShowDb.cs` - Movie, Show, Seat, constraints, indexes.
3. `Data/Migrations/..._InitialCreate.cs` - first tables.
4. `Data/Migrations/..._AddSeatCategories.cs` - Regular/Premium. Old seats become Regular; old price is renamed, not lost.
5. `Data/Migrations/ShowDbModelSnapshot.cs` - current model.
6. `Data/Seeder.cs` - sample data (one show starts in 10 minutes, to show "closed").
7. `Api/Errors.cs` - global error handling and logging.
8. `Api/ShowsController.cs` - list, seats, hold, confirm, release. **The no-double-sale code is `LockSeats`.**
9. `HoldSweeper.cs` - frees expired holds.
10. `Program.cs` - connects everything.

## 4. Booking Service
1. `appsettings.json` - port 5101 and Show Service URL.
2. `Data/BookingDb.cs` and the three files in `Data/Migrations`.
3. `Api/Errors.cs`.
4. `ShowClient.cs` - HttpClient calls.
5. `BookingFlow.cs` - hold > payment > confirm; release on failure; reject late payment.
6. `BookingRecovery.cs` - 5-minute expiry and retries.
7. `Api/BookingsController.cs` - validation and endpoints.
8. `Program.cs` - retry, timeout, registration.

## 5. Concurrency test
`tests/ConcurrencyTest/Program.cs` - 20 requests start at the same moment.

## 6. Angular
    npx @angular/cli@22 new web --style=css --ssr=false --routing
1. `proxy.conf.json` and add it to `angular.json` under serve > options.
2. `src/app/api.ts` - HTTP calls and X-User-Id header.
3. `show-list.ts`, `seat-selection.ts`, `booking-result.ts` - the three screens.
4. `app.ts`, `app.routes.ts`, `app.config.ts`, `styles.css`.

## 7. Run
Follow "Run" in README.md, then open http://localhost:4200.

## 8. Check every requirement
| Test | How | Expected |
|---|---|---|
| Booking | Choose seats > Hold > Pay (success) | Confirmed |
| Failed payment | Pay (failure) | Cancelled, seats free again |
| Max 6 | Pick a 7th seat | Error message |
| 15-minute rule | First show in the list | Booking closed |
| 5-minute expiry | Hold and wait | Expired, seats free |
| Late payment | Call payment API on the expired booking | 410 |
| No double sale | Run the concurrency test | 1 success, 19 conflicts |
| Recovery | Hold, stop Show Service, pay, start it again | Confirming, then Confirmed |
| Idempotency | Send same POST twice with same Idempotency-Key | Same booking id |
| Old price kept | In show_db: `UPDATE "Shows" SET "RegularPrice"=99;` | Old booking total unchanged |

## 9. Check migration 2 keeps data (optional, on an empty database)
    dotnet ef database update InitialCreate --project src/ShowService
Insert a movie, show and seat with SQL, then:

    dotnet ef database update --project src/ShowService
The seat now has Category = Regular and the price is in RegularPrice.

## 10. Submit
Run everything once, then push to Git or send the ZIP.
