# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a **CodeIgniter 3.x** web application for video conferencing and meeting management. The application integrates with BigBlueButton for meetings, Stripe/PayPal for payments, and includes features for user management, file sharing, galleries, appointments, reminders, and todo lists.

## Technology Stack

- **Framework**: CodeIgniter 3.x (PHP 5.6+ required)
- **Database**: MySQL (via mysqli driver)
- **Video Conferencing**: BigBlueButton integration
- **Payment Processing**: Stripe and PayPal
- **PDF Generation**: DomPDF library
- **Frontend**: Bootstrap-based admin panel with jQuery plugins

## Development Setup

### Environment Configuration

The application environment is set in `index.php` via the `ENVIRONMENT` constant (defaults to 'development'). Update this for production deployments.

### Database Configuration

Configure database settings in `application/config/database.php`. The application uses the `mysqli` driver with autoload enabled.

### Base URL Configuration

Set the base URL in `application/config/config.php`:
```php
$config['base_url'] = 'http://localhost/joinmebig.com';
```

### URL Rewriting

The application uses mod_rewrite to remove `index.php` from URLs. The `.htaccess` file in the root handles this:
```apache
RewriteEngine on
RewriteCond %{REQUEST_FILENAME} !-f
RewriteCond %{REQUEST_FILENAME} !-d
RewriteRule .* index.php/$0 [PT,L]
```

The `$config['index_page']` is set to empty string in config.php to support clean URLs.

## Architecture & Code Structure

### MVC Pattern

The application follows CodeIgniter's MVC architecture:

- **Controllers** (`application/controllers/`): Handle HTTP requests and coordinate between models and views
  - Main controllers: `Home_controller`, `Author` (admin login), `User_controller`
  - API controllers in `application/controllers/api/` namespace
  - Feature-specific controllers: `Post_controller`, `Gallery_controller`, `Appointment_controller`, etc.

- **Models** (`application/models/`): Handle database operations and business logic
  - Core models: `Author_model`, `Register_model`, `Calender_model`
  - Feature models: `Post_model`, `Gallery_model`, `Appointment_model`, `Todo_model`, etc.

- **Views** (`application/views/`): HTML templates organized by feature
  - `admin/` - Admin panel views
  - Frontend views at root level (home.php, about-us.php, etc.)
  - `includes/` - Shared components (header, footer, navigation)

### Routing

Routes are defined in `application/config/routes.php` with extensive custom routing:

- Frontend routes: `/home`, `/about-us`, `/plans`, `/contact-us`, etc.
- Admin routes: `/author/*` (dashboard, user management, content management)
- API routes: `/api/*` (RESTful endpoints for mobile/frontend)

Default controller is `home_controller`.

### Session Management

Sessions are auto-loaded and used for authentication:
- `AyaUserLoginId` - Logged in user ID
- `AyaUserRole` - User role ID
- `AyaUserName` - User display name
- `UserLogo` - User profile image

### Custom Libraries

Located in `application/libraries/`:

- **Bigbluebutton_lib**: Integration with BigBlueButton video conferencing API
  - Creates meetings, generates join URLs, manages meeting lifecycle
  - Configured via `application/config/bigbluebutton.php`

- **Paypal_lib**: PayPal payment integration
  - Configured via `application/config/paypallib_config.php`

- **stripe-php/**: Stripe payment processing library

- **dompdf/**: PDF generation from HTML

- **App_authorization**: API request authorization (for API endpoints)

- **Json**: JSON encoding/decoding wrapper

- **Timezone**: Timezone management utilities

### Custom Helpers

Located in `application/helpers/`:

- **security_helper.php**: Password encoding/decoding functions
  - `encode($str)` - Encodes passwords with token
  - `decode($str)` - Decodes encoded passwords
  - `hashcode($str)` / `revhashcode($str)` - Base64 encoding utilities
  - Token code: 'SMARTTECHSOFTWARE'

- **tea_helper.php**: Additional utility functions

Both helpers are auto-loaded in `application/config/autoload.php`.

### Auto-loaded Resources

Configured in `application/config/autoload.php`:
- **Libraries**: `session`, `database`, `cart`
- **Helpers**: `url`, `form`, `security_helper`, `tea_helper`

### API Architecture

API controllers are in `application/controllers/api/` and follow a RESTful pattern:
- **Register_api**: User registration, login, profile management, email verification
- **Service_api**: Content delivery (categories, videos, news)
- **Calender_controller**: Meeting management, scheduling, attendance
- **File_controller**: File sharing operations

API responses use JSON format with standard structure:
```php
['status' => 1|0, 'msg' => 'message', 'data' => [...]]
```

API endpoints typically check HTTP method (GET/POST) before processing.

## Key Features & Modules

### User Management
- Registration with email/mobile verification
- Login/logout with session management
- Password reset functionality
- Profile management
- Role-based access (role_id in register table)

### Meeting Management (BigBlueButton)
- Schedule meetings with multiple participants
- Meeting invitations and acceptance workflow
- Meeting history and takeaways
- Join meeting via generated URLs
- Meeting status tracking (accepted/rejected/pending)

### Content Management
- **Videos**: Upload and categorize videos with sub-categories
- **News**: Publish news articles with categories
- **Gallery**: Photo gallery management
- **File Sharing**: Share files between users

### Subscription & Payments
- Subscription plan management
- Stripe and PayPal payment integration
- Plan activation/deactivation
- Active plan tracking

### Personal Management Tools
- **Appointments**: Schedule and track appointments
- **Reminders**: Set reminders for events
- **Todo List**: Task management
- **Occasions**: Track special occasions
- **Documents**: Document management

### Email System
- Email verification for new users
- Password reset emails
- Meeting invitations
- Configured via CodeIgniter's email library

## Common Development Patterns

### Database Queries

Models typically extend `CI_Model` and use CodeIgniter's Query Builder:

```php
// Count records with conditions
$this->db->where($conditionArray)->count_all_results($tableName);

// Get records with conditions
$this->db->get_where($tableName, $conditionArray);

// Update with method chaining
$this->db->where('id', $id)->update($tableName, $dataArray);
```

### Controller Structure

Controllers follow this pattern:
```php
class Controller_name extends CI_Controller {
    public function __construct() {
        parent::__construct();
        $this->load->model('model_name');
        // Additional setup
    }

    public function index() {
        // Default action
    }
}
```

### Authentication Check

Admin controllers should check session:
```php
if($this->session->userdata('AyaUserLoginId') == ''){
    redirect('author'); // Redirect to login
}
```

### View Loading

Controllers load views with data arrays:
```php
$data['title'] = 'Page Title';
$this->load->view('admin/template/header', $data);
$this->load->view('admin/content', $data);
$this->load->view('admin/template/footer');
```

## File Organization

- `/application/` - CodeIgniter application code
- `/system/` - CodeIgniter framework core
- `/assets/` - Frontend assets (CSS, JS, images, plugins)
- `/assets_old/` - Legacy assets
- `/assest_front/` - Frontend-specific assets
- `/uploads/` - User uploaded files
- `/composer.json` - PHP dependencies

## Important Notes

### Security Considerations

- Password encoding uses custom functions in `security_helper.php` with a hardcoded token
- Database credentials should be secured and not committed to version control
- BigBlueButton API credentials are in config files
- Payment gateway credentials (Stripe, PayPal) are in config files

### CodeIgniter 3.x Conventions

- Controllers and models use capitalized filenames with class name matching
- Views use lowercase filenames with underscores
- Database table names are typically lowercase
- Foreign key relationships are manual (CodeIgniter doesn't have built-in ORM)

### Third-party Dependencies

Major dependencies are included in `/application/libraries/`:
- Stripe PHP SDK (stripe-php/)
- DomPDF with font libraries
- BigBlueButton integration is custom-built

### Testing

The codebase doesn't include a test suite. When adding tests, use PHPUnit (specified in composer.json dev dependencies).

## Database Migrations & Seeding

This codebase doesn't include SQL schema files. See **MIGRATION_GUIDE.md** for:
- Complete database table structures inferred from the codebase
- How to create and run CodeIgniter 3 migrations (manually, no auto-generation)
- How to create seeders for initial data
- Migration examples for all major tables

CodeIgniter 3 migrations are enabled/disabled in `application/config/migration.php`.
