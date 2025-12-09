# Migration and Seeding Guide for CodeIgniter 3.x

## Overview

This CodeIgniter 3.x application doesn't have SQL files, but you can create migrations and seeders to manage the database schema.

## Setup Migrations

### 1. Enable Migrations

Edit `application/config/migration.php`:

```php
$config['migration_enabled'] = TRUE;  // Change from FALSE
$config['migration_type'] = 'timestamp';
$config['migration_table'] = 'migrations';
$config['migration_auto_latest'] = FALSE;
$config['migration_version'] = 0;
$config['migration_path'] = APPPATH.'migrations/';
```

### 2. Create Migrations Directory

```bash
mkdir -p application/migrations
```

### 3. Create Migration Files

CodeIgniter 3 doesn't have auto-generators, so create migrations manually with timestamp naming:
`YYYYMMDDHHIISS_migration_name.php`

Example: `20231209120000_create_register_table.php`

## Database Tables Structure

Based on code analysis, here are the main tables:

### Core User Tables

**register** - User registration and authentication
```sql
CREATE TABLE `register` (
  `id` INT(11) UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `user_id` VARCHAR(255) NULL,
  `name` VARCHAR(255) NOT NULL,
  `email_id` VARCHAR(255) NOT NULL UNIQUE,
  `mobile_no` VARCHAR(50) NULL,
  `password` VARCHAR(255) NOT NULL,
  `image` VARCHAR(255) NULL,
  `role_id` INT(11) DEFAULT 2,
  `status` TINYINT(1) DEFAULT 1,
  `verified_email` TINYINT(1) DEFAULT 0,
  `verified_mobile` TINYINT(1) DEFAULT 0,
  `token_code` VARCHAR(255) NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

**subscription** - Subscription plans
```sql
CREATE TABLE `subscription` (
  `id` INT(11) UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `name` VARCHAR(255) NOT NULL,
  `details` TEXT NULL,
  `amount` DECIMAL(10,2) NOT NULL,
  `duration` INT(11) NOT NULL,
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

**purchase** - Payment transactions
```sql
CREATE TABLE `purchase` (
  `id` INT(11) UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `purchase_id` VARCHAR(255) NULL,
  `user_id` INT(11) NOT NULL,
  `subscription_id` INT(11) NOT NULL,
  `amount` DECIMAL(10,2) NOT NULL,
  `payment_status` TINYINT(1) DEFAULT 0,
  `payment_date` DATE NULL,
  `txn_id` VARCHAR(255) NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

### Content Management Tables

**category** - Main categories
```sql
CREATE TABLE `category` (
  `id` INT(11) UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `name` VARCHAR(255) NOT NULL,
  `image` VARCHAR(255) NULL,
  `status` TINYINT(1) DEFAULT 1,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

**sub_category** - Sub-categories
```sql
CREATE TABLE `sub_category` (
  `id` INT(11) UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `category_id` INT(11) NOT NULL,
  `name` VARCHAR(255) NOT NULL,
  `status` TINYINT(1) DEFAULT 1,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`category_id`) REFERENCES `category`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

**video** - Video uploads
```sql
CREATE TABLE `video` (
  `id` INT(11) UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `video_id` VARCHAR(255) NULL,
  `title` VARCHAR(255) NOT NULL,
  `details` TEXT NULL,
  `category_id` INT(11) NULL,
  `sub_category_id` INT(11) NULL,
  `video` VARCHAR(255) NOT NULL,
  `image` VARCHAR(255) NULL,
  `status` TINYINT(1) DEFAULT 1,
  `created_by` INT(11) NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

**news** - News articles
```sql
CREATE TABLE `news` (
  `id` INT(11) UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `news_id` VARCHAR(255) NULL,
  `title` VARCHAR(255) NOT NULL,
  `details` TEXT NULL,
  `category_id` INT(11) NULL,
  `sub_category_id` INT(11) NULL,
  `image` VARCHAR(255) NULL,
  `status` TINYINT(1) DEFAULT 1,
  `created_by` INT(11) NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

### Meeting Management Tables

**meeting_schedule** - Meeting information
```sql
CREATE TABLE `meeting_schedule` (
  `id` INT(11) UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `meeting_id` VARCHAR(255) NOT NULL UNIQUE,
  `title` VARCHAR(255) NOT NULL,
  `meeting_start_date` DATETIME NOT NULL,
  `meeting_end_date` DATETIME NULL,
  `starting_time` TIME NULL,
  `ending_time` TIME NULL,
  `password` VARCHAR(255) NULL,
  `created_by` INT(11) NOT NULL,
  `status` VARCHAR(50) DEFAULT 'pending',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

**meeting_schedule_details** - Meeting participants
```sql
CREATE TABLE `meeting_schedule_details` (
  `id` INT(11) UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `schedule_id` INT(11) NOT NULL,
  `participate_id` INT(11) NOT NULL,
  `meeting_status` VARCHAR(50) DEFAULT 'pending',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`schedule_id`) REFERENCES `meeting_schedule`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

**meeting_history** - Meeting notes and history
```sql
CREATE TABLE `meeting_history` (
  `id` INT(11) UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `meeting_id` VARCHAR(255) NOT NULL,
  `user_id` INT(11) NOT NULL,
  `agenda` TEXT NULL,
  `takeaway` TEXT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

### Personal Management Tables

**appointment** - User appointments
```sql
CREATE TABLE `appointment` (
  `id` INT(11) UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `user_id` INT(11) NOT NULL,
  `title` VARCHAR(255) NOT NULL,
  `date` DATE NOT NULL,
  `start_time` TIME NULL,
  `end_time` TIME NULL,
  `location` VARCHAR(255) NULL,
  `whom_meet` VARCHAR(255) NULL,
  `note` TEXT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

**reminder** - User reminders
```sql
CREATE TABLE `reminder` (
  `id` INT(11) UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `user_id` INT(11) NOT NULL,
  `title` VARCHAR(255) NOT NULL,
  `type` VARCHAR(50) NULL,
  `start_date` DATE NULL,
  `end_date` DATE NULL,
  `note` TEXT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

**occasion** - Special occasions
```sql
CREATE TABLE `occasion` (
  `id` INT(11) UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `user_id` INT(11) NOT NULL,
  `name` VARCHAR(255) NOT NULL,
  `occasion_type` VARCHAR(50) NULL,
  `start_date` DATE NULL,
  `end_date` DATE NULL,
  `relation` VARCHAR(100) NULL,
  `note` TEXT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

**todo** - Todo items
```sql
CREATE TABLE `todo` (
  `id` INT(11) UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `user_id` INT(11) NOT NULL,
  `title` VARCHAR(255) NOT NULL,
  `location` VARCHAR(255) NULL,
  `place_visit` VARCHAR(255) NULL,
  `date` DATE NULL,
  `start_time` TIME NULL,
  `category_id` INT(11) NULL,
  `list` VARCHAR(255) NULL,
  `note` TEXT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

**todo_category** - Todo categories
```sql
CREATE TABLE `todo_category` (
  `id` INT(11) UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `name` VARCHAR(255) NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

**todo_list** - Todo lists
```sql
CREATE TABLE `todo_list` (
  `id` INT(11) UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `name` VARCHAR(255) NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

**documents** - Document management
```sql
CREATE TABLE `documents` (
  `id` INT(11) UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `user_id` INT(11) NOT NULL,
  `name` VARCHAR(255) NOT NULL,
  `doc_no` VARCHAR(100) NULL,
  `issue_date` DATE NULL,
  `expiry_date` DATE NULL,
  `issued_by` VARCHAR(255) NULL,
  `country_issue` VARCHAR(100) NULL,
  `file` VARCHAR(255) NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

### Gallery Tables

**gallery_category** - Gallery categories
```sql
CREATE TABLE `gallery_category` (
  `id` INT(11) UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `name` VARCHAR(255) NOT NULL,
  `details` TEXT NULL,
  `cover_image` VARCHAR(255) NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

**gallery** - Gallery images
```sql
CREATE TABLE `gallery` (
  `id` INT(11) UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `user_id` INT(11) NOT NULL,
  `category_id` INT(11) NULL,
  `title` VARCHAR(255) NULL,
  `image` VARCHAR(255) NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`category_id`) REFERENCES `gallery_category`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

### File Sharing

**file_share** - Shared files
```sql
CREATE TABLE `file_share` (
  `id` INT(11) UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `file_id` VARCHAR(255) NULL,
  `user_id` INT(11) NOT NULL,
  `title` VARCHAR(255) NOT NULL,
  `details` TEXT NULL,
  `image` VARCHAR(255) NULL,
  `share_by` VARCHAR(255) NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

### Features

**features_master** - Master features
```sql
CREATE TABLE `features_master` (
  `id` INT(11) UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `master_id` VARCHAR(255) NULL,
  `name` VARCHAR(255) NOT NULL,
  `slug_name` VARCHAR(255) NULL,
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

**features** - Feature details
```sql
CREATE TABLE `features` (
  `id` INT(11) UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `master_id` INT(11) NULL,
  `title` VARCHAR(255) NOT NULL,
  `details` TEXT NULL,
  `item_number` INT(11) NULL,
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

## Migration Example

Create `application/migrations/20231209120000_create_register_table.php`:

```php
<?php
defined('BASEPATH') OR exit('No direct script access allowed');

class Migration_Create_register_table extends CI_Migration {

    public function up()
    {
        $this->dbforge->add_field(array(
            'id' => array(
                'type' => 'INT',
                'constraint' => 11,
                'unsigned' => TRUE,
                'auto_increment' => TRUE
            ),
            'user_id' => array(
                'type' => 'VARCHAR',
                'constraint' => '255',
                'null' => TRUE,
            ),
            'name' => array(
                'type' => 'VARCHAR',
                'constraint' => '255',
            ),
            'email_id' => array(
                'type' => 'VARCHAR',
                'constraint' => '255',
            ),
            'password' => array(
                'type' => 'VARCHAR',
                'constraint' => '255',
            ),
            'role_id' => array(
                'type' => 'INT',
                'constraint' => 11,
                'default' => 2,
            ),
            'status' => array(
                'type' => 'TINYINT',
                'constraint' => 1,
                'default' => 1,
            ),
            'verified_email' => array(
                'type' => 'TINYINT',
                'constraint' => 1,
                'default' => 0,
            ),
            'token_code' => array(
                'type' => 'VARCHAR',
                'constraint' => '255',
                'null' => TRUE,
            ),
            'created_at' => array(
                'type' => 'TIMESTAMP',
                'default' => 'CURRENT_TIMESTAMP',
            ),
        ));
        $this->dbforge->add_key('id', TRUE);
        $this->dbforge->create_table('register');

        // Add unique index
        $this->db->query('ALTER TABLE register ADD UNIQUE KEY `email_id` (`email_id`)');
    }

    public function down()
    {
        $this->dbforge->drop_table('register');
    }
}
```

## Running Migrations

### Option 1: Via Controller (Recommended for Development)

Create `application/controllers/Migrate.php`:

```php
<?php
defined('BASEPATH') OR exit('No direct script access allowed');

class Migrate extends CI_Controller
{
    public function index()
    {
        $this->load->library('migration');

        if ($this->migration->current() === FALSE)
        {
            show_error($this->migration->error_string());
        }
        else
        {
            echo "Migrations ran successfully!";
        }
    }

    public function version($version)
    {
        $this->load->library('migration');

        if ($this->migration->version($version) === FALSE)
        {
            show_error($this->migration->error_string());
        }
        else
        {
            echo "Migration to version $version successful!";
        }
    }
}
```

Then visit: `http://localhost/joinmebig.com/migrate`

### Option 2: Via CLI

CodeIgniter 3 doesn't have great CLI support, but you can use:

```bash
php index.php migrate
```

(Requires setting up CLI controller)

## Seeding Data

CodeIgniter 3 doesn't have built-in seeders. Create a custom seeder controller:

`application/controllers/Seed.php`:

```php
<?php
defined('BASEPATH') OR exit('No direct script access allowed');

class Seed extends CI_Controller
{
    public function index()
    {
        $this->seed_all();
        echo "Database seeded successfully!";
    }

    private function seed_all()
    {
        $this->seed_subscriptions();
        $this->seed_categories();
        $this->seed_features();
    }

    private function seed_subscriptions()
    {
        $data = array(
            array(
                'name' => 'Basic Plan',
                'details' => 'Basic subscription plan',
                'amount' => 9.99,
                'duration' => 30,
                'is_active' => 1
            ),
            array(
                'name' => 'Premium Plan',
                'details' => 'Premium subscription plan',
                'amount' => 19.99,
                'duration' => 30,
                'is_active' => 1
            )
        );

        $this->db->insert_batch('subscription', $data);
    }

    private function seed_categories()
    {
        $data = array(
            array('name' => 'Technology', 'status' => 1),
            array('name' => 'Business', 'status' => 1),
            array('name' => 'Education', 'status' => 1),
        );

        $this->db->insert_batch('category', $data);
    }

    private function seed_features()
    {
        // Add feature seeding logic
    }
}
```

Run: `http://localhost/joinmebig.com/seed`

## Alternative: Export from Existing Database

If you have access to a working instance of this application:

```bash
# Export structure only
mysqldump -u username -p --no-data database_name > schema.sql

# Export with data
mysqldump -u username -p database_name > database.sql
```

## Quick Start Commands

```bash
# 1. Create migrations directory
mkdir -p application/migrations

# 2. Enable migrations in application/config/migration.php
# Set $config['migration_enabled'] = TRUE;

# 3. Create your migration files (use examples above)

# 4. Run migrations via browser
# Visit: http://localhost/joinmebig.com/migrate

# 5. Seed data
# Visit: http://localhost/joinmebig.com/seed
```

## Important Notes

1. **No Auto-Generation**: CodeIgniter 3 doesn't auto-generate migrations like Laravel
2. **Manual Creation**: You must manually create migration files based on the table structures above
3. **Timestamps**: Use format `YYYYMMDDHHIISS_description.php`
4. **Class Names**: Migration class names must match: `Migration_Description` (capitalize first letter)
5. **Security**: Remove or protect the Migrate and Seed controllers in production

## Recommended Approach

1. Use the table schemas provided above to create migrations
2. Create one migration file per table or logically grouped tables
3. Use the Migrate controller to run migrations during development
4. Export final SQL once database is set up for production deployment
