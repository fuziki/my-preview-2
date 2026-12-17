import Foundation

// MARK: - L10n

/// タイプセーフなローカライズ文言アクセサ（swiftgen生成コードの代替）
public enum L10n {

    // MARK: - Common

    public enum Common {
        public static var cancel: String { tr("common.cancel") }
        public static var clear: String { tr("common.clear") }
        public static var save: String { tr("common.save") }
        public static var done: String { tr("common.done") }
        public static var copiedToClipboard: String { tr("common.copied_to_clipboard") }
    }

    // MARK: - FileBrowser

    public enum FileBrowser {
        public static var openFolder: String { tr("file_browser.open_folder") }
        public static var viewMode: String { tr("file_browser.view_mode") }
        public static var viewModeList: String { tr("file_browser.view_mode_list") }
        public static var viewModeGrid: String { tr("file_browser.view_mode_grid") }
        public static var saveFormat: String { tr("file_browser.save_format") }
        public static var sortOrder: String { tr("file_browser.sort_order") }
        public static var sortOrderNewestFirst: String { tr("file_browser.sort_order_newest_first") }
        public static var sortOrderOldestFirst: String { tr("file_browser.sort_order_oldest_first") }
        public static var clearCache: String { tr("file_browser.clear_cache") }
        public static var clearCacheAlertMessage: String { tr("file_browser.clear_cache_alert_message") }
        public static var columnCount: String { tr("file_browser.column_count") }
        public static var columnCountDecrement: String { tr("file_browser.column_count_decrement") }
        public static var columnCountIncrement: String { tr("file_browser.column_count_increment") }
        public static var jumpToLastViewed: String { tr("file_browser.jump_to_last_viewed") }
        public static var ratingFeature: String { tr("file_browser.rating_feature") }
        public static var ratingFilterOff: String { tr("file_browser.rating_filter_off") }
        public static var ratingFilterStars: String { tr("file_browser.rating_filter_stars") }
        public static var ratingFilterComparison: String { tr("file_browser.rating_filter_comparison") }
        public static var ratingFilterAtLeast: String { tr("file_browser.rating_filter_at_least") }
        public static var ratingFilterAtMost: String { tr("file_browser.rating_filter_at_most") }
        public static var ratingFilterExactly: String { tr("file_browser.rating_filter_exactly") }
        public static var filterTitle: String { tr("file_browser.filter_title") }
        public static var colorLabel: String { tr("file_browser.color_label") }
        public static var savedFilterTitle: String { tr("file_browser.saved_filter_title") }
        public static var savedFilterAll: String { tr("file_browser.saved_filter_all") }
        public static var savedFilterSavedOnly: String { tr("file_browser.saved_filter_saved_only") }
        public static var savedFilterUnsavedOnly: String { tr("file_browser.saved_filter_unsaved_only") }
        public static var captureDateFilterTitle: String { tr("file_browser.capture_date_filter_title") }
        public static var captureDateFilterStart: String { tr("file_browser.capture_date_filter_start") }
        public static var captureDateFilterEnd: String { tr("file_browser.capture_date_filter_end") }
        public static var pipAutoAdvanceInterval: String { tr("file_browser.pip_auto_advance_interval") }

        public static func pipAutoAdvanceIntervalValue(_ seconds: Int) -> String {
            tr("file_browser.pip_auto_advance_interval_value", seconds)
        }

        public static var buttonAutoAdvanceInterval: String { tr("file_browser.button_auto_advance_interval") }

        public static func buttonAutoAdvanceIntervalValue(_ milliseconds: Int) -> String {
            tr("file_browser.button_auto_advance_interval_value", milliseconds)
        }

        public static var overlayButtonSize: String { tr("file_browser.overlay_button_size") }
        public static var overlayButtonSizeFooter: String { tr("file_browser.overlay_button_size_footer") }
        public static var overlayButtonSizeSmall: String { tr("file_browser.overlay_button_size_small") }
        public static var overlayButtonSizeMedium: String { tr("file_browser.overlay_button_size_medium") }
        public static var overlayButtonSizeLarge: String { tr("file_browser.overlay_button_size_large") }

        public static var appIcon: String { tr("file_browser.app_icon") }
        public static var appIconRed: String { tr("file_browser.app_icon_red") }
        public static var appIconGreen: String { tr("file_browser.app_icon_green") }
        public static var appIconYellow: String { tr("file_browser.app_icon_yellow") }
        public static var appIconBlue: String { tr("file_browser.app_icon_blue") }
        public static var appIconPink: String { tr("file_browser.app_icon_pink") }

        public static var ratingOnSave: String { tr("file_browser.rating_on_save") }
        public static var ratingOnSaveFooter: String { tr("file_browser.rating_on_save_footer") }

        public enum KeywordPeriods {
            public static var title: String { tr("file_browser.keyword_periods.title") }
            public static var footer: String { tr("file_browser.keyword_periods.footer") }
            public static var empty: String { tr("file_browser.keyword_periods.empty") }
            public static var emptyDescription: String { tr("file_browser.keyword_periods.empty_description") }
            public static var add: String { tr("file_browser.keyword_periods.add") }
            public static var edit: String { tr("file_browser.keyword_periods.edit") }
            public static var name: String { tr("file_browser.keyword_periods.name") }
            public static var start: String { tr("file_browser.keyword_periods.start") }
            public static var end: String { tr("file_browser.keyword_periods.end") }
            public static var invalidRange: String { tr("file_browser.keyword_periods.invalid_range") }
        }

        public static var advancedSettings: String { tr("file_browser.advanced_settings") }
        public static var saveAll: String { tr("file_browser.save_all") }
        public static var bulkSaveTitle: String { tr("file_browser.bulk_save_title") }
        public static var bulkSaveCancel: String { tr("file_browser.bulk_save_cancel") }

        public static func bulkSaveProgress(_ completed: Int, _ total: Int) -> String {
            tr("file_browser.bulk_save_progress", completed, total)
        }

        public static func ratingFilterStarValue(_ stars: Int) -> String {
            tr("file_browser.rating_filter_star_value", stars)
        }

        public static func columnCountValue(_ count: Int) -> String {
            tr("file_browser.column_count_value", count)
        }

        public static func sectionTitleWithCount(_ title: String, _ count: Int) -> String {
            tr("file_browser.section_title_with_count", title, count)
        }

        public enum EmptyState {
            public static var noFolder: String { tr("file_browser.empty_state.no_folder") }
            public static var loading: String { tr("file_browser.empty_state.loading") }
            public static var noPhotos: String { tr("file_browser.empty_state.no_photos") }
            public static var noMatchingPhotos: String { tr("file_browser.empty_state.no_matching_photos") }
        }
    }

    // MARK: - ColorLabel

    public enum ColorLabel {
        /// カラーラベルのrawValue（"green"等）から表示名を引く
        public static func name(forRawValue rawValue: String) -> String {
            tr("color_label.\(rawValue)")
        }
    }

    // MARK: - PhotoViewer

    public enum PhotoViewer {
        public static var saveIdle: String { tr("photo_viewer.save_idle") }
        public static var saveSaving: String { tr("photo_viewer.save_saving") }
        public static var saveCompleted: String { tr("photo_viewer.save_completed") }
        public static var saveFailed: String { tr("photo_viewer.save_failed") }
        public static var exifFNumberLabel: String { tr("photo_viewer.exif_f_number_label") }
        public static var exifFocalLengthLabel: String { tr("photo_viewer.exif_focal_length_label") }
        public static var exifFlashFiredLabel: String { tr("photo_viewer.exif_flash_fired_label") }

        public static func lastSavedLabel(_ dateString: String) -> String {
            tr("photo_viewer.last_saved_label", dateString)
        }
    }

    // MARK: - 現在の言語

    /// アプリが対応する言語（英語・日本語のみ）から解決される現在のLocale。
    /// 端末の言語設定に対応言語がなければ英語にフォールバックする。
    public static var currentLocale: Locale {
        Locale(identifier: Bundle.module.preferredLocalizations.first ?? "en")
    }

    // MARK: - Private

    private static func tr(_ key: String, _ args: CVarArg...) -> String {
        let format = NSLocalizedString(key, tableName: "Localizable", bundle: .module, comment: "")
        return args.isEmpty ? format : String(format: format, locale: currentLocale, arguments: args)
    }
}
