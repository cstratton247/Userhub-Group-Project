# project6-group7 — UserHub

UserHub is a Ruby on Rails application where users register, manage their profile and address, and write posts with attachments. Administrators manage every user, post, and attachment from a dashboard.

All models, controllers, views, and routes were written by hand (no scaffolding).

## Team Members and Contributions
    - Salman Mahamed
        -Set up the Rails project and the shared GitHub repository
        -Built user registration, login, and logout with sessions and bcrypt password hashing (has_secure_password)
        -Built the user profile pages (view, edit, delete account) with profile picture upload through Active Storage
        -Added username and role (user/admin) to users, administrator access checks, and deleted-account tracking for the dashboard
        -Created the site layout with reusable header, footer, and error message partials, plus the static Home, Help, and About pages
        -Wrote the base stylesheet and the initial seed data, including the administrator account
    - Christian Stratton
        -Built post CRUD (create, view, edit, delete) nested under each user, with search by title, filtering by attachments, and sorting
        -Built attachments: add/remove files on a post, with name/type/size validation and a maximum of five per post
        -Built the address form so each user can add, edit, or remove one address, shown on their profile
        -Added the UserScoped concern so only the owner or an administrator can access a user's posts, attachments, and address
        -Added migrations for addresses and attachments, updated the seed data with addresses, posts, and attachments
        -Added responsive styling for posts, panels, tables, and forms, plus reusable partials for error messages, the address panel, and the posts summary
    - Aarnav Bhagwan
        -Built the administrator reports (Master Report, User Detail Report, Post Report) with CSV export and print-to-PDF
        -Added Reports links to the navigation bar, dashboard and Manage Users page; added quick search to the dashboard
        -Cleaned up the Manage Users table (username/role columns, formatted dates, delete confirmation, responsive wrapper)
        -Replaced the placeholder home page with a UserHub landing page
        -Rewrote the automated tests and fixtures (models, access control, reports, CSV export)
    - Sebastian Tejerina
        -Created an administrator dashboard page which displays statistics such as total posts, total users, etc
        -Improved the manage users page for admins by adding a search box an dsorting
        -Added a create user page for administrators that allows them to create new users without logging out
        -Added a manage posts page that lets you see posts by all users and search, filter, and sort them
        -Added information about the project and how to run it to the readme

## Tech stack

- Ruby 4.0.6
- Rails 7.1
- SQLite
- `bcrypt` for password hashing (`has_secure_password`)
- Active Storage for profile pictures
- `faker` for seed data

## Getting started

```bash
bundle install
bin/rails db:prepare
bin/rails db:seed
bin/rails server
```

Then open <http://localhost:3000>.

To wipe the local database and reseed it:

```bash
bin/rails db:reset
```

### Troubleshooting `sqlite3` install errors (macOS)

If `bundle install` fails with `An error occurred while installing sqlite3`, install the build tools and point Bundler at Homebrew's SQLite:

```bash
xcode-select --install
brew install sqlite3 pkg-config
bundle config set --local build.sqlite3 "--with-sqlite3-dir=$(brew --prefix sqlite3)"
bundle install
```

## Test accounts

The seed file creates one administrator and about 80 regular users, each with an address and five posts with 0–3 attachments.

| Role  | Email               | Password    |
|-------|---------------------|-------------|
| Admin | `admin@example.com` | `Admin123!` |

Seeded users get random passwords. To try the app as a regular user, register a new account at `/users/new`.

## Features

### Users

- Register, log in, and log out.
- View and edit their profile, including an optional profile picture (JPG, PNG, or WebP, up to 5 MB).
- Add, edit, or remove one address.
- Create, view, edit, and delete posts.
- Search their posts by title, filter by whether a post has attachments, and sort by title or date.
- Add up to five attachments to a post and remove them.
- See their total number of posts and their five most recent posts on their profile.
- Delete their account, which also deletes their posts, attachments, and address.

### Administrators

- **Dashboard** (`/admin`): total users, posts, attachments, and deleted accounts; recently registered users; recently created posts. Admins land here after logging in.
- **Manage Users** (`/users`): list all users, search by ID, username, or email, and sort by date created, date updated, or name. Admins can view, edit, and delete any user.
- **Create User** (`/users/new`): create a new account without being logged out.
- **Manage Posts** (`/admin/posts`): list every user's posts with their attachments; search by post title or attachment file name; filter and sort; view, edit, or delete posts; remove individual attachments.
- **Reports** (`/admin/reports`): every report shows the date and the administrator's name, and has **Export CSV** and **Print / Save as PDF** buttons.
  - **Master Report** (`/admin/reports/master`): user ID, username, email, address, and number of posts for every user. Searchable.
  - **User Detail Report** (`/admin/reports/user?user_id=1`): one user's ID, username, email, full address, and their posts with created/updated dates.
  - **Post Report** (`/admin/reports/posts`, optionally `?user_id=1`): each post's ID, title, dates, attachment names and count, plus the total number of attachments.
  - Add `.csv` to any report URL (e.g. `/admin/reports/master.csv`) to download it.

## Data model

| Model            | Key fields                                        | Relationships                                                          |
|------------------|---------------------------------------------------|------------------------------------------------------------------------|
| `User`           | name, username, email, phone, title, role, password_digest | `has_many :posts`, `has_one :address`, `has_one_attached :profile_picture` |
| `Address`        | street, city, state                               | `belongs_to :user` (one per user)                                      |
| `Post`           | title, content                                    | `belongs_to :user`, `has_many :attachments`                            |
| `Attachment`     | file_name, file_type, file_size                   | `belongs_to :post`                                                     |
| `DeletedAccount` | timestamps                                        | A row is recorded each time a user is deleted, for dashboard statistics |

Deleting a user cascades to their posts, attachments, and address.

## Validation

Validation runs on the server (model validations) and in the browser (HTML `required`, `minlength`, and `maxlength` attributes).

- **User:** name required; username at least 3 characters and unique; valid, unique email; password at least 6 characters; role must be `user` or `admin`.
- **Address:** street, city, and state required.
- **Post:** title and content required.
- **Attachment:** file name and type required; size greater than 0; at most five per post.

Validation errors appear above the form, and success or failure messages appear as flash banners.

## Security

- Passwords are hashed with bcrypt through `has_secure_password` and are never displayed.
- Strong parameters permit only the expected fields. `user_id` and `role` are never accepted from forms.
- Users can only access their own profile, address, posts, and attachments. Administrators can access everything.
- Admin pages require an administrator account.
- Search terms are escaped before use in SQL `LIKE` queries, and sort columns are restricted to a fixed list.
- Reports and CSV exports require an administrator. Exported cells that start with `=`, `+`, `-` or `@` are prefixed with `'` so spreadsheet apps cannot run them as formulas (CSV injection).
- The session is reset on login and logout.

## Data structures

- **Hash:** the Master Report counts every user's posts with one `GROUP BY` query, giving a `{ user_id => post_count }` hash that the report looks up by user ID.
- **Arrays:** reports load posts and attachments into arrays (`to_a`) and total them with `sum`/`map`.

## Running tests

```bash
bin/rails test
```

Fixture users all have the password `password123` (admin: `admin@example.com`).

## Known limitations

- Attachments store only the file name, type, and size; the file itself is not saved.
