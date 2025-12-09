# News Tinder

A modern, interactive news reading application that transforms news consumption into an engaging swipe-based experience. Browse articles, customize your preferences, and discover content that matches your interests.

## Features

- **Swipe Interface**: Tinder-style interface for browsing and rating news articles
- **Personalized Recommendations**: AI-powered article matching based on your preferences
- **User Preferences**: Customizable interest levels across 40+ news categories
- **Comments & Reactions**: Engage with articles through comments and reactions
- **Credibility Scores**: Source credibility ratings to help identify reliable news
- **Public Feed**: Discover trending articles based on community engagement
- **Liked Articles**: Save and revisit articles you've liked
- **User Profiles**: Customizable profiles with bio and LinkedIn integration

## Tech Stack

- **Ruby**: Latest Ruby version
- **Rails**: 8.1.1
- **Database**: SQLite3
- **Authentication**: Devise
- **JavaScript**: Stimulus (via Hotwire)
- **Styling**: Custom CSS with modern glassmorphism design
- **External APIs**:
  - NewsAPI for article fetching
  - OpenAI for article categorization and analysis

## Prerequisites

Before you begin, ensure you have the following installed:

- Ruby (latest stable version)
- Rails 8.1.1
- Bundler
- SQLite3
- Node.js and npm (for JavaScript dependencies)

## Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd news_tinder
   ```

2. **Install dependencies**
   ```bash
   bundle install
   ```

3. **Set up environment variables**
   
   Create a `.env` file in the root directory:
   ```bash
   # NewsAPI Configuration
   news_api_key=your_newsapi_key_here
   
   # OpenAI Configuration
   openai_api_key=your_openai_api_key_here
   ```
   
   Get your API keys:
   - NewsAPI: https://newsapi.org/
   - OpenAI: https://platform.openai.com/

4. **Set up the database**
   ```bash
   rails db:create
   rails db:migrate
   rails db:seed  # Optional: seed initial data
   ```

5. **Start the server**
   ```bash
   rails server
   ```

   Visit `http://localhost:3000` in your browser.

## Database Setup

The application uses SQLite3 for development. The database schema includes:

- **Users**: User accounts with authentication
- **User Preferences**: Category preference vectors for personalization
- **News Articles**: Article data with metadata and categorization
- **News Sources**: Source information with credibility scores
- **Swipes**: User article interactions (likes/dislikes)
- **Comments**: User comments on articles
- **Comment Reactions**: Reactions (upvotes/downvotes) on comments

## Usage

### Getting Started

1. **Sign Up**: Create a new account or sign in
2. **Set Preferences**: Adjust your interest levels for different news categories
3. **Start Swiping**: Browse articles and swipe right (like) or left (pass)
4. **Engage**: Read articles, leave comments, and react to discussions
5. **Explore**: Check out public trending articles and your liked articles collection

### Key Features

#### Swipe Interface
- Swipe right to like an article
- Swipe left to pass on an article
- View article details and read full content
- See credibility scores and category tags

#### Preferences
- Adjust interest levels (0-100) for each category
- Categories include: finance, world_news, science, politics, technology, health, entertainment, and more
- Preferences influence article recommendations

#### Comments & Reactions
- Add comments on articles
- React to comments with upvotes/downvotes
- Delete your own comments

#### Public Feed
- View trending articles based on community engagement
- See article rankings and engagement statistics

## Project Structure

```
news_tinder/
├── app/
│   ├── controllers/        # Application controllers
│   ├── models/            # ActiveRecord models
│   ├── services/          # Service objects (NewsAPI, OpenAI)
│   ├── views/             # ERB templates
│   ├── assets/            # CSS and JavaScript
│   └── helpers/           # View helpers
├── config/
│   ├── routes.rb          # Application routes
│   ├── database.yml       # Database configuration
│   └── environments/      # Environment-specific configs
├── db/
│   ├── migrate/           # Database migrations
│   └── schema.rb          # Database schema
└── lib/
    └── tasks/             # Rake tasks
```

## Services

### NewsAPI Service
Fetches news articles from the NewsAPI service. Supports:
- Top headlines by country
- Everything endpoint with search and filters

### OpenAI Service
Analyzes articles and provides:
- Category scoring across 40+ categories
- Article summarization and analysis

### Source Credibility Service
Evaluates and assigns credibility scores to news sources.

## Development

### Running Tests
```bash
rails test
```

### Code Quality
```bash
# Run RuboCop
bundle exec rubocop

# Run Brakeman (security scanner)
bundle exec brakeman

# Run bundler-audit (security audit)
bundle exec bundler-audit
```

### Database Migrations
```bash
# Create a new migration
rails generate migration MigrationName

# Run migrations
rails db:migrate

# Rollback last migration
rails db:rollback
```

## Deployment

The application includes Docker and Kamal configuration for containerized deployment. For production deployment:

1. Update `config/deploy.yml` with your deployment settings
2. Configure production environment variables
3. Set up a production database (PostgreSQL recommended)
4. Deploy using Kamal or your preferred deployment method

## Environment Variables

Required environment variables:

- `news_api_key`: Your NewsAPI key
- `openai_api_key`: Your OpenAI API key

Optional variables can be configured in `config/environments/production.rb` or via your deployment platform.

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- NewsAPI for providing news data
- OpenAI for AI-powered categorization
- Rails community for the excellent framework
- All contributors and users of this application

## Support

For issues, questions, or contributions, please open an issue on the GitHub repository.
