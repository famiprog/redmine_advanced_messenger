class NotificationsStatus 
    attr_accessor :count
    attr_accessor :user
    attr_accessor :parent
    attr_accessor :last_notification
    # logins of the authors of the counted notes/messages; @see MP_MyPageTad.feature_FU_filter_users
    attr_reader :author_logins

    def initialize(count = 0, user = nil, parent = nil)
        @count = count
        @user = user
        @parent = parent
        @last_notification = nil
        @author_logins = []
    end

    # entity = Journal or Message
    def add_author_of(entity)
        author = entity.is_a?(Journal) ? entity.user : entity.author
        login = author&.login
        @author_logins << login if login.present? && !@author_logins.include?(login)
    end
end
