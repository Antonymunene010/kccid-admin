# KCC ID Dashboard

A comprehensive admin dashboard for the KCC ID identity management system built with Flutter.

## Features

- **Dashboard Overview**: Real-time KPIs, login trends, provider distribution, and top client apps
- **User Management**: List, search, filter, and manage users with detailed profiles
- **Client Applications**: Manage OAuth client apps, view metrics, rotate secrets
- **Authentication Analytics**: Monitor auth requests, success rates, and failure reasons
- **Session Management**: View and revoke active user sessions
- **Security Center**: Security alerts, suspicious IPs, and threat monitoring
- **Audit Logs**: Comprehensive activity logging with filtering and export
- **Settings**: Configure system settings, security policies, and notifications

## Architecture

```
lib/
├── config/           # App configuration
├── data/
│   ├── models/       # Data models with JSON serialization
│   └── providers/    # Riverpod state providers
├── screens/          # Page screens
├── services/         # API services
├── theme/            # App theming (light/dark)
└── widgets/          # Reusable UI components
```

## Tech Stack

- **Framework**: Flutter 3.x
- **State Management**: Riverpod
- **HTTP Client**: http package
- **Charts**: fl_chart
- **Data Tables**: Flutter Material `DataTable` (with mobile card list fallback)
- **Secure Storage**: flutter_secure_storage
- **Date Formatting**: intl

## Getting Started

### Prerequisites

- Flutter SDK 3.0+
- Dart SDK 3.0+

### Installation

1. Clone the repository:
```bash
git clone https://github.com/Antonymunene010/kccid-admin.git
cd kccid-admin
```

2. Install dependencies:
```bash
flutter pub get
```

3. Configure the API endpoint when building or running if you need to override production:
```bash
flutter run -d chrome --dart-define=API_BASE_URL=https://auth.bigkpay.com
flutter build web --dart-define=API_BASE_URL=https://auth.bigkpay.com
```

If omitted, the dashboard defaults to `https://auth.bigkpay.com`.

4. Run the app:
```bash
# Web (recommended for dashboard)
flutter run -d chrome

# Desktop
flutter run -d macos  # or windows, linux

# Mobile (for testing)
flutter run -d ios    # or android
```

## Development

### Running Tests

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage
```

### Code Analysis

```bash
flutter analyze
```

### Building for Production

```bash
# Web
flutter build web

# Desktop
flutter build macos  # or windows, linux
```

## API Integration

The dashboard connects to the KCC ID backend API. Ensure the following endpoints are available:

### Dashboard
- `GET /admin/dashboard/stats` - Dashboard statistics
- `GET /admin/dashboard/login-trends` - Login trend data
- `GET /admin/dashboard/provider-distribution` - Auth provider stats
- `GET /admin/dashboard/top-clients` - Top client apps by usage

### Users
- `GET /admin/users` - List users with pagination
- `GET /admin/users/:id` - Get user details
- `PUT /admin/users/:id` - Update user
- `POST /admin/users/:id/suspend` - Suspend user
- `POST /admin/users/:id/activate` - Activate user
- `GET /admin/users/:id/sessions` - Get user sessions
- `GET /admin/users/:id/audit-logs` - Get user audit logs

### Client Apps
- `GET /admin/clients` - List client apps
- `GET /admin/clients/:id` - Get client details
- `POST /admin/clients` - Create client app
- `PUT /admin/clients/:id` - Update client app
- `DELETE /admin/clients/:id` - Delete client app
- `POST /admin/clients/:id/rotate-secret` - Rotate client secret

### Audit Logs
- `GET /admin/audit-logs` - List audit logs with filtering
- `GET /admin/audit-logs/actions` - Get available actions

### Security
- `GET /admin/security/alerts` - List security alerts
- `POST /admin/security/alerts/:id/resolve` - Resolve alert
- `GET /admin/security/metrics` - Security metrics
- `GET /admin/security/suspicious-ips` - Suspicious IPs
- `POST /admin/security/block-ip` - Block IP address

## Screens

| Screen | Description |
|--------|-------------|
| Login | Admin authentication |
| Dashboard | Overview with KPIs and charts |
| Users | User list with search and filters |
| User Details | Individual user profile and actions |
| Client Apps | OAuth client management |
| Authentication | Auth analytics and metrics |
| Sessions | Active session management |
| Security | Security alerts and IP blocking |
| Audit Logs | Activity log viewer |
| Settings | System configuration |

## Theming

The dashboard supports light and dark themes. Toggle between themes using the theme button in the top bar.

Theme colors are defined in `lib/theme/app_theme.dart`.

## Contributing

1. Create a feature branch
2. Make your changes
3. Run tests and analysis
4. Submit a pull request

## License

Proprietary - KCC Internal Use Only
