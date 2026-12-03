# MovieIT

A movie discovery and planning web application that allows users to search for movies, apply advanced filters, checking streaming availability, and manage personal watchlists and schedules. 

**Live Application:** https://movieit.dcism.org

## Key Features
* **Movie Discovery & Advanced Filtering**: Browse trending, popular, and upcoming titles, or narrow results using multi-select genres (Match Any or Match All), language filters, runtime range sliders, and minimum rating thresholds.

* **Streaming Availability**: View where movies are available to stream, rent, or buy via Watchmode and TMDB integrations.

* **Cloud-Synced Personal Planner**: Powered by Supabase PostgreSQL so watchlists, scheduled movie nights, watch logs, ratings, reviews, and notification preferences persist across sessions and devices.

* **Google Calendar Sync**: Connect a Google account through OAuth 2.0 to automatically create, update, and remove scheduled movie nights on your primary Google Calendar, complete with customizable reminder lead times, automatic token refresh, and timezone-aware scheduling.

* **Watch Analytics & Roulette**: Track viewing habits with an interactive monthly calendar, weekly watch streaks, monthly goals, runtime and genre breakdowns, platform statistics, and a Watchlist Roulette picker for undecided movie nights.

* **Authentication & Privacy**: Supports email/password accounts and Google sign-in via Supabase Auth, alongside a dedicated public privacy policy page.

## Tech Stack
* **Frontend:** Flutter Web (Dart)
* **Backend:** Node.js, Express.js
* **DB + Auth:** Supabase
* **External APIs:** TMDB API (Movie Metadata), Watchmode API (Streaming Sources), Google Calendar API

## Project Architecture
* **Frontend State Management:** Provider (`MovieProvider`)
* **Routing:** GoRouter
* **API Communication:** `http` package for Dart, `axios` for Node.js
* **Backend Responsibilities:** Acts as a proxy for TMDB and Watchmode to secure API keys, format requests (e.g., translating arrays into TMDB syntax), and reduce payload sizes before serving the frontend.
