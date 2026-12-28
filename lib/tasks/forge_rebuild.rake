# frozen_string_literal: true

namespace :forge do
  namespace :rebuild do
    desc "Apply config/forge_rebuild_sites.yml (dispatch URL, import flags, optional PAT)"
    task sync_sites: :environment do
      path = Rails.root.join("config/forge_rebuild_sites.yml")
      abort "Missing #{path}" unless path.exist?

      sites = YAML.safe_load_file(path)
      abort "forge_rebuild_sites.yml is empty" if sites.blank?

      token = ENV["FORGE_GITHUB_REBUILD_DISPATCH_TOKEN"].presence
      updated = 0

      sites.each do |domain, cfg|
        website = Website.find_by(domain: domain.to_s)
        unless website
          warn "Skipping unknown domain #{domain}"
          next
        end

        repo = cfg.fetch("repository")
        attrs = {
          rebuild_webhook_url: "https://api.github.com/repos/#{repo}/dispatches",
          imports_articles: cfg.fetch("imports_articles", false),
          imports_faqs: cfg.fetch("imports_faqs", false),
          imports_reviews: cfg.fetch("imports_reviews", false)
        }
        attrs[:rebuild_webhook_token] = token if token.present?

        website.update!(attrs)
        updated += 1
        puts "Synced #{domain} → #{repo}"
      end

      puts "Updated #{updated} website(s)."
      warn "FORGE_GITHUB_REBUILD_DISPATCH_TOKEN unset; URLs and flags synced only." if token.blank?
    end
  end
end
