class AdvancedMessengerSettings

    public

    def self.get_setting(name)
        return Setting.plugin_redmine_advanced_messenger[name]
    end

    MAX_ISSUES_INITIAL_DISPLAY_DEFAULT = 50

    # nil => show all. @see MP_MyPageTad.feature_PAG_pagination
    # Setting absent (e.g. settings saved before this setting existed) => default; present but empty => show all.
    def self.max_issues_initial_display
        settings = Setting.plugin_redmine_advanced_messenger
        return MAX_ISSUES_INITIAL_DISPLAY_DEFAULT unless settings.key?(:max_issues_initial_display) || settings.key?('max_issues_initial_display')
        value = settings[:max_issues_initial_display].to_s.strip
        return nil if value.empty? || value.to_i <= 0
        value.to_i
    end
end