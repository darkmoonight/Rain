///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'strings.g.dart';

// Path: <root>
typedef TranslationsEnUs = Translations; // ignore: unused_element
class Translations with BaseTranslations<AppLocale, Translations> {
	/// Returns the current translations of the given [context].
	///
	/// Usage:
	/// final t = Translations.of(context);
	static Translations of(BuildContext context) => InheritedLocaleData.of<AppLocale, Translations>(context).translations;

	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.enUs,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <en-US>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	dynamic operator[](String key) => _meta.getTranslation(key);

	late final Translations _root = this; // ignore: unused_field

	Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

	// Translations

	/// en-US: 'No Internet'
	String get no_inter => 'No Internet';

	/// en-US: 'Edit city information'
	String get edit_city_hint => 'Edit city information';

	/// en-US: 'Unable to determine your location'
	String get location_not_found => 'Unable to determine your location';

	/// en-US: 'mi'
	String get mi => 'mi';

	/// en-US: 'Next'
	String get next => 'Next';

	/// en-US: 'Discard'
	String get discard => 'Discard';

	/// en-US: 'East'
	String get east => 'East';

	/// en-US: 'End time'
	String get time_end => 'End time';

	/// en-US: 'Hourly weather variables'
	String get hourly_variables => 'Hourly weather variables';

	/// en-US: 'UV-index'
	String get uv_index => 'UV-index';

	/// en-US: 'Clear sky'
	String get clear_sky => 'Clear sky';

	/// en-US: '24-hour'
	String get k_24 => '24-hour';

	/// en-US: 'Add a city'
	String get no_weather_card => 'Add a city';

	/// en-US: 'Drizzle'
	String get drizzle => 'Drizzle';

	/// en-US: 'Humidity'
	String get humidity => 'Humidity';

	/// en-US: 'Telegram'
	String get telegram => 'Telegram';

	/// en-US: 'Functions'
	String get functions => 'Functions';

	/// en-US: 'Cities'
	String get cities => 'Cities';

	/// en-US: 'Southeast'
	String get southeast => 'Southeast';

	/// en-US: 'Please enter a valid number'
	String get validate_number => 'Please enter a valid number';

	/// en-US: 'City'
	String get city => 'City';

	/// en-US: 'High'
	String get uv_high => 'High';

	/// en-US: 'Time in the city'
	String get time => 'Time in the city';

	/// en-US: 'Low'
	String get uv_low => 'Low';

	/// en-US: 'Contact Us'
	String get name3 => 'Contact Us';

	/// en-US: 'Minimum apparent temperature'
	String get apparent_temperature_min => 'Minimum apparent temperature';

	/// en-US: 'Direction'
	String get direction => 'Direction';

	/// en-US: 'Rain showers'
	String get heavy_rains => 'Rain showers';

	/// en-US: 'Maximum apparent temperature'
	String get apparent_temperature_max => 'Maximum apparent temperature';

	/// en-US: '12-hour'
	String get k_12 => '12-hour';

	/// en-US: 'Discord'
	String get discord => 'Discord';

	/// en-US: 'Are you sure you want to discard your changes?'
	String get discard_changes => 'Are you sure you want to discard your changes?';

	/// en-US: 'Notifications'
	String get notifications => 'Notifications';

	/// en-US: 'Notification sound'
	String get notification_sound => 'Notification sound';

	/// en-US: 'mph'
	String get mph => 'mph';

	/// en-US: 'West'
	String get west => 'West';

	/// en-US: 'Value must be between -90 and 90'
	String get validate90 => 'Value must be between -90 and 90';

	/// en-US: 'Convenient Design'
	String get name2 => 'Convenient Design';

	/// en-US: 'Feels'
	String get feels => 'Feels';

	/// en-US: 'Precipitation probability'
	String get precipitation_probability => 'Precipitation probability';

	/// en-US: 'Licenses'
	String get license => 'Licenses';

	/// en-US: 'Reload widgets'
	String get reload_widget => 'Reload widgets';

	/// en-US: 'Widgets reloaded'
	String get reload_widget_success => 'Widgets reloaded';

	/// en-US: 'Could not reload widgets'
	String get reload_widget_failed => 'Could not reload widgets';

	/// en-US: 'Widget background (light)'
	String get widget_background_light => 'Widget background (light)';

	/// en-US: 'Widget background (dark)'
	String get widget_background_dark => 'Widget background (dark)';

	/// en-US: 'Transparent'
	String get widget_background_transparent => 'Transparent';

	/// en-US: 'Widget text (light)'
	String get widget_text_light => 'Widget text (light)';

	/// en-US: 'Widget text (dark)'
	String get widget_text_dark => 'Widget text (dark)';

	/// en-US: 'Reset to Material You'
	String get reset_to_material_you => 'Reset to Material You';

	/// en-US: 'Reset all widget colors'
	String get reset_all_widget_colors => 'Reset all widget colors';

	/// en-US: 'Widget colors reset'
	String get reset_all_widget_colors_success => 'Widget colors reset';

	/// en-US: 'Large weather display'
	String get large_element => 'Large weather display';

	/// en-US: 'Unsaved changes'
	String get unsaved_changes => 'Unsaved changes';

	/// en-US: 'Freezing Drizzle'
	String get drizzling_rain => 'Freezing Drizzle';

	/// en-US: 'Cloudy'
	String get cloudy => 'Cloudy';

	/// en-US: 'Widget'
	String get widget => 'Widget';

	/// en-US: 'Battery usage'
	String get widget_battery => 'Battery usage';

	/// en-US: 'Material You forecast (1×1)'
	String get widget_material_you_compact => 'Material You forecast (1×1)';

	/// en-US: 'Material You current weather'
	String get widget_material_you_current => 'Material You current weather';

	/// en-US: 'Material You clock & day'
	String get widget_material_you_clock => 'Material You clock & day';

	/// en-US: 'Precipitation'
	String get precipitation => 'Precipitation';

	/// en-US: 'Delete'
	String get delete => 'Delete';

	/// en-US: 'Clearing the cache'
	String get deleted_cache_store => 'Clearing the cache';

	/// en-US: 'Map'
	String get map => 'Map';

	/// en-US: 'If you encounter any issues, please contact us via email or in the application reviews.'
	String get description3 => 'If you encounter any issues, please contact us via email or in the application reviews.';

	/// en-US: 'North'
	String get north => 'North';

	/// en-US: 'System of measures'
	String get measurements => 'System of measures';

	/// en-US: 'Get Started'
	String get start => 'Get Started';

	/// en-US: 'Settings'
	String get settings_full => 'Settings';

	/// en-US: 'High'
	String get high => 'High';

	/// en-US: 'Daily weather variables'
	String get daily_variables => 'Daily weather variables';

	/// en-US: 'Low'
	String get low => 'Low';

	/// en-US: 'Thunderstorm'
	String get thunderstorm => 'Thunderstorm';

	/// en-US: 'Application version'
	String get version => 'Application version';

	/// en-US: 'Project on'
	String get project => 'Project on';

	/// en-US: 'AMOLED-theme'
	String get amoled_theme => 'AMOLED-theme';

	/// en-US: 'Are you sure you want to delete the city?'
	String get deleted_card_weather_query => 'Are you sure you want to delete the city?';

	/// en-US: 'Northeast'
	String get northeast => 'Northeast';

	/// en-US: 'Fog'
	String get fog => 'Fog';

	/// en-US: 'All navigation is designed to interact with the application as conveniently and quickly as possible.'
	String get description2 => 'All navigation is designed to interact with the application as conveniently and quickly as possible.';

	/// en-US: 'mm'
	String get mm => 'mm';

	/// en-US: 'Find your city'
	String get search_city => 'Find your city';

	/// en-US: '12-day weather forecast'
	String get weather_more => '12-day weather forecast';

	/// en-US: 'Round degrees'
	String get round_degree => 'Round degrees';

	/// en-US: 'W/m2'
	String get w_m2 => 'W/m2';

	/// en-US: 'Search or enter city data manually'
	String get create_city_hint => 'Search or enter city data manually';

	/// en-US: 'Please enter the name'
	String get validate_name => 'Please enter the name';

	/// en-US: 'Sunrise'
	String get sunrise => 'Sunrise';

	/// en-US: 'km'
	String get km => 'km';

	/// en-US: 'District'
	String get district => 'District';

	/// en-US: 'Southwest'
	String get southwest => 'Southwest';

	/// en-US: 'Degrees'
	String get degrees => 'Degrees';

	/// en-US: 'Clear cache'
	String get clear_cache_store => 'Clear cache';

	/// en-US: 'Skip'
	String get skip => 'Skip';

	/// en-US: 'hPa'
	String get h_pa => 'hPa';

	/// en-US: 'Appearance'
	String get appearance => 'Appearance';

	/// en-US: 'Start time'
	String get time_start => 'Start time';

	/// en-US: 'km/h'
	String get kph => 'km/h';

	/// en-US: 'Are you sure you want to clear the cache?'
	String get deleted_cache_store_query => 'Are you sure you want to clear the cache?';

	/// en-US: 'Our groups'
	String get groups => 'Our groups';

	/// en-US: 'System'
	String get system => 'System';

	/// en-US: 'Sunset'
	String get sunset => 'Sunset';

	/// en-US: 'Day length · ${hours}h ${minutes}m'
	String day_length({required Object hours, required Object minutes}) => 'Day length · ${hours}h ${minutes}m';

	/// en-US: 'Dewpoint'
	String get dewpoint => 'Dewpoint';

	/// en-US: 'Shortwave radiation'
	String get shortwave_radiation => 'Shortwave radiation';

	/// en-US: 'Language'
	String get language => 'Language';

	/// en-US: 'Hide map'
	String get hide_map => 'Hide map';

	/// en-US: 'Cancel'
	String get cancel => 'Cancel';

	/// en-US: 'Close'
	String get close => 'Close';

	/// en-US: 'Loading...'
	String get loading => 'Loading...';

	/// en-US: 'Time format'
	String get timeformat => 'Time format';

	/// en-US: 'Latitude'
	String get lat => 'Latitude';

	/// en-US: 'Data'
	String get data => 'Data';

	/// en-US: 'Visibility'
	String get visibility => 'Visibility';

	/// en-US: 'Deleting a city'
	String get deleted_card_weather => 'Deleting a city';

	/// en-US: 'Celsius'
	String get celsius => 'Celsius';

	/// en-US: 'Enable the location service to get weather data for the current location.'
	String get no_location => 'Enable the location service to get weather data for the current location.';

	/// en-US: 'Create'
	String get create => 'Create';

	/// en-US: 'Edit'
	String get edit => 'Edit';

	/// en-US: 'Search...'
	String get search => 'Search...';

	/// en-US: 'Extreme'
	String get uv_extreme => 'Extreme';

	/// en-US: 'Light'
	String get light => 'Light';

	/// en-US: 'Cloudcover'
	String get cloudcover => 'Cloudcover';

	/// en-US: 'Very high'
	String get uv_very_high => 'Very high';

	/// en-US: 'Snow'
	String get snow => 'Snow';

	/// en-US: 'Done'
	String get done => 'Done';

	/// en-US: 'Theme'
	String get theme => 'Theme';

	/// en-US: 'Weather'
	String get name => 'Weather';

	/// en-US: 'Frequency (in hours)'
	String get time_range => 'Frequency (in hours)';

	/// en-US: 'About the app'
	String get about_app => 'About the app';

	/// en-US: 'Save'
	String get save => 'Save';

	/// en-US: 'Evapotranspiration'
	String get evaporation => 'Evapotranspiration';

	/// en-US: 'Freezing Rain'
	String get freezing_rain => 'Freezing Rain';

	/// en-US: 'Moderate'
	String get uv_average => 'Moderate';

	/// en-US: 'Reset to default'
	String get reset_color => 'Reset to default';

	/// en-US: 'Metric'
	String get metric => 'Metric';

	/// en-US: 'Overcast'
	String get overcast => 'Overcast';

	/// en-US: 'Pressure'
	String get pressure => 'Pressure';

	/// en-US: 'inch'
	String get inch => 'inch';

	/// en-US: 'Imperial'
	String get imperial => 'Imperial';

	/// en-US: 'Location'
	String get location => 'Location';

	/// en-US: 'An error occurred'
	String get error_occurred => 'An error occurred';

	/// en-US: 'Please enter a value'
	String get validate_value => 'Please enter a value';

	/// en-US: 'Longitude'
	String get lon => 'Longitude';

	/// en-US: 'Wind'
	String get wind => 'Wind';

	/// en-US: 'Normal'
	String get normal => 'Normal';

	/// en-US: 'Dark'
	String get dark => 'Dark';

	/// en-US: 'Set.'
	String get settings => 'Set.';

	/// en-US: 'South'
	String get south => 'South';

	/// en-US: 'Gust'
	String get windgusts => 'Gust';

	/// en-US: 'Northwest'
	String get northwest => 'Northwest';

	/// en-US: 'Data by Open-Meteo (CC-BY 4.0)'
	String get open_meteo => 'Data by Open-Meteo (CC-BY 4.0)';

	/// en-US: 'OpenStreetMap contributors'
	String get open_street_map_contributors => 'OpenStreetMap contributors';

	/// en-US: 'Radar'
	String get radar => 'Radar';

	/// en-US: 'Nowcast'
	String get radar_nowcast => 'Nowcast';

	/// en-US: 'Radar by LibreWXR (CC-BY 4.0)'
	String get radar_attribution => 'Radar by LibreWXR (CC-BY 4.0)';

	/// en-US: 'Layers'
	String get radar_layers => 'Layers';

	/// en-US: 'Play'
	String get radar_play => 'Play';

	/// en-US: 'Motion arrows'
	String get radar_arrows => 'Motion arrows';

	/// en-US: 'Storm cells'
	String get radar_cells => 'Storm cells';

	/// en-US: 'Lightning'
	String get radar_lightning => 'Lightning';

	/// en-US: 'Weather alerts'
	String get radar_alerts => 'Weather alerts';

	/// en-US: 'Satellite'
	String get radar_satellite => 'Satellite';

	/// en-US: 'Radar coverage'
	String get radar_coverage => 'Radar coverage';

	/// en-US: 'Radar palette'
	String get radar_palette => 'Radar palette';

	/// en-US: 'Smooth radar'
	String get radar_smooth => 'Smooth radar';

	/// en-US: 'Snow colors'
	String get radar_snow => 'Snow colors';

	/// en-US: 'Expires'
	String get radar_alert_expires => 'Expires';

	/// en-US: 'Hazards'
	String get radar_alert_hazards => 'Hazards';

	/// en-US: 'Marine'
	String get radar_hazard_marine => 'Marine';

	/// en-US: 'Flood'
	String get radar_hazard_flood => 'Flood';

	/// en-US: 'Thunderstorm'
	String get radar_hazard_thunderstorm => 'Thunderstorm';

	/// en-US: 'Winter'
	String get radar_hazard_winter => 'Winter';

	/// en-US: 'Wind'
	String get radar_hazard_wind => 'Wind';

	/// en-US: 'Fire'
	String get radar_hazard_fire => 'Fire';

	/// en-US: 'Heat'
	String get radar_hazard_heat => 'Heat';

	/// en-US: 'Fog'
	String get radar_hazard_fog => 'Fog';

	/// en-US: 'Air quality'
	String get radar_hazard_air_quality => 'Air quality';

	/// en-US: 'Expected'
	String get radar_alert_status_expected => 'Expected';

	/// en-US: 'Active'
	String get radar_alert_status_active => 'Active';

	/// en-US: 'Expired'
	String get radar_alert_status_expired => 'Expired';

	/// en-US: 'View full alert'
	String get radar_alert_open => 'View full alert';

	/// en-US: 'Open source alert'
	String get radar_alert_open_source => 'Open source alert';

	/// en-US: 'Decision-support only — not a substitute for official warnings from your national weather service.'
	String get radar_alert_disclaimer => 'Decision-support only — not a substitute for official warnings from your national weather service.';

	/// en-US: 'Lightning: NOAA GOES-R GLM / EUMETSAT MTG LI'
	String get radar_lightning_attribution => 'Lightning: NOAA GOES-R GLM / EUMETSAT MTG LI';

	/// en-US: 'LibreWXR data sources'
	String get radar_data_sources => 'LibreWXR data sources';

	/// en-US: 'Some composites CC-BY-SA — see data sources'
	String get radar_data_sources_note => 'Some composites CC-BY-SA — see data sources';

	/// en-US: 'Max dBZ'
	String get radar_cell_dbz => 'Max dBZ';

	/// en-US: 'Motion'
	String get radar_cell_speed => 'Motion';

	/// en-US: 'Energy'
	String get radar_lightning_energy => 'Energy';

	/// en-US: 'Rain'
	String get rain => 'Rain';

	/// en-US: 'mmHg'
	String get mm_hg => 'mmHg';

	/// en-US: 'Value must be between -180 and 180'
	String get validate180 => 'Value must be between -180 and 180';

	/// en-US: 'Weather application with an up-to-date forecast for each hour, day, and week for any location.'
	String get description => 'Weather application with an up-to-date forecast for each hour, day, and week for any location.';

	/// en-US: 'Fahrenheit'
	String get fahrenheit => 'Fahrenheit';

	/// en-US: 'm/s'
	String get m_s => 'm/s';

	/// en-US: 'Dynamic colors'
	String get material_color => 'Dynamic colors';

	/// en-US: 'Color palette'
	String get color_palette => 'Color palette';

	/// en-US: 'Purple'
	String get color_palette_purple => 'Purple';

	/// en-US: 'Blue'
	String get color_palette_blue => 'Blue';

	/// en-US: 'Teal'
	String get color_palette_teal => 'Teal';

	/// en-US: 'Green'
	String get color_palette_green => 'Green';

	/// en-US: 'Orange'
	String get color_palette_orange => 'Orange';

	/// en-US: 'Red'
	String get color_palette_red => 'Red';

	/// en-US: 'Pink'
	String get color_palette_pink => 'Pink';

	/// en-US: 'Cyan'
	String get color_palette_cyan => 'Cyan';

	/// en-US: 'Indigo'
	String get color_palette_indigo => 'Indigo';

	/// en-US: 'Sky'
	String get color_palette_sky => 'Sky';

	/// en-US: 'Mint'
	String get color_palette_mint => 'Mint';

	/// en-US: 'Lime'
	String get color_palette_lime => 'Lime';

	/// en-US: 'Amber'
	String get color_palette_amber => 'Amber';

	/// en-US: 'Coral'
	String get color_palette_coral => 'Coral';

	/// en-US: 'Crimson'
	String get color_palette_crimson => 'Crimson';

	/// en-US: 'Rose'
	String get color_palette_rose => 'Rose';

	/// en-US: 'Brown'
	String get color_palette_brown => 'Brown';

	/// en-US: 'Slate'
	String get color_palette_slate => 'Slate';

	/// en-US: 'Navy'
	String get color_palette_navy => 'Navy';

	/// en-US: 'Gold'
	String get color_palette_gold => 'Gold';

	/// en-US: 'Grape'
	String get color_palette_grape => 'Grape';

	/// en-US: 'Forest'
	String get color_palette_forest => 'Forest';

	/// en-US: 'Turquoise'
	String get color_palette_turquoise => 'Turquoise';

	/// en-US: 'Violet'
	String get color_palette_violet => 'Violet';

	/// en-US: 'Lavender'
	String get color_palette_lavender => 'Lavender';

	/// en-US: 'Lilac'
	String get color_palette_lilac => 'Lilac';

	/// en-US: 'Orchid'
	String get color_palette_orchid => 'Orchid';

	/// en-US: 'Magenta'
	String get color_palette_magenta => 'Magenta';

	/// en-US: 'Raspberry'
	String get color_palette_raspberry => 'Raspberry';

	/// en-US: 'Wine'
	String get color_palette_wine => 'Wine';

	/// en-US: 'Maroon'
	String get color_palette_maroon => 'Maroon';

	/// en-US: 'Peach'
	String get color_palette_peach => 'Peach';

	/// en-US: 'Copper'
	String get color_palette_copper => 'Copper';

	/// en-US: 'Yellow'
	String get color_palette_yellow => 'Yellow';

	/// en-US: 'Olive'
	String get color_palette_olive => 'Olive';

	/// en-US: 'Sage'
	String get color_palette_sage => 'Sage';

	/// en-US: 'Emerald'
	String get color_palette_emerald => 'Emerald';

	/// en-US: 'Jade'
	String get color_palette_jade => 'Jade';

	/// en-US: 'Aqua'
	String get color_palette_aqua => 'Aqua';

	/// en-US: 'Azure'
	String get color_palette_azure => 'Azure';

	/// en-US: 'Cobalt'
	String get color_palette_cobalt => 'Cobalt';

	/// en-US: 'Midnight'
	String get color_palette_midnight => 'Midnight';

	/// en-US: 'Charcoal'
	String get color_palette_charcoal => 'Charcoal';

	/// en-US: 'Sand'
	String get color_palette_sand => 'Sand';

	/// en-US: 'Confirm'
	String get confirm => 'Confirm';

	/// en-US: 'No results'
	String get no_results => 'No results';

	/// en-US: 'Failed to load cities'
	String get cities_load_error => 'Failed to load cities';

	/// en-US: 'City not found'
	String get city_not_found => 'City not found';

	/// en-US: 'Retry'
	String get retry => 'Retry';

	/// en-US: 'Air quality'
	String get air_quality => 'Air quality';

	/// en-US: 'AQI standard'
	String get aqi_standard => 'AQI standard';

	/// en-US: 'European AQI'
	String get aqi_european => 'European AQI';

	/// en-US: 'US AQI'
	String get aqi_american => 'US AQI';

	/// en-US: 'Good'
	String get aqi_good => 'Good';

	/// en-US: 'Fair'
	String get aqi_fair => 'Fair';

	/// en-US: 'Moderate'
	String get aqi_moderate => 'Moderate';

	/// en-US: 'Poor'
	String get aqi_poor => 'Poor';

	/// en-US: 'Very poor'
	String get aqi_very_poor => 'Very poor';

	/// en-US: 'Extremely poor'
	String get aqi_extremely_poor => 'Extremely poor';

	/// en-US: 'Unhealthy for sensitive groups'
	String get aqi_unhealthy_sensitive => 'Unhealthy for sensitive groups';

	/// en-US: 'Unhealthy'
	String get aqi_unhealthy => 'Unhealthy';

	/// en-US: 'Very unhealthy'
	String get aqi_very_unhealthy => 'Very unhealthy';

	/// en-US: 'Hazardous'
	String get aqi_hazardous => 'Hazardous';

	/// en-US: 'PM2.5'
	String get pm25 => 'PM2.5';

	/// en-US: 'PM10'
	String get pm10 => 'PM10';

	/// en-US: 'O₃'
	String get ozone => 'O₃';

	/// en-US: 'CO'
	String get co => 'CO';

	/// en-US: 'NO₂'
	String get no2 => 'NO₂';

	/// en-US: 'SO₂'
	String get so2 => 'SO₂';

	/// en-US: 'Pollutants'
	String get pollutants => 'Pollutants';

	/// en-US: 'European'
	String get european => 'European';

	/// en-US: 'American'
	String get american => 'American';

	/// en-US: 'Great air for outdoor activities.'
	String get aqi_advice_good => 'Great air for outdoor activities.';

	/// en-US: 'Generally fine. Sensitive people may want to limit long outdoor exertion.'
	String get aqi_advice_fair => 'Generally fine. Sensitive people may want to limit long outdoor exertion.';

	/// en-US: 'Sensitive groups should reduce prolonged time outdoors.'
	String get aqi_advice_moderate => 'Sensitive groups should reduce prolonged time outdoors.';

	/// en-US: 'Limit outdoor activity, especially if you are sensitive to air pollution.'
	String get aqi_advice_poor => 'Limit outdoor activity, especially if you are sensitive to air pollution.';

	/// en-US: 'Avoid prolonged outdoor exertion. Everyone may feel health effects.'
	String get aqi_advice_very_poor => 'Avoid prolonged outdoor exertion. Everyone may feel health effects.';

	/// en-US: 'Stay indoors if possible. Outdoor activity is not recommended.'
	String get aqi_advice_extremely_poor => 'Stay indoors if possible. Outdoor activity is not recommended.';

	/// en-US: 'Hourly European AQI from Open-Meteo (Copernicus CAMS). The overall index is the maximum of the individual indices for PM2.5, PM10, ozone, NO₂, and SO₂. Scale: 0–20 good, 20–40 fair, 40–60 moderate, 60–80 poor, 80–100 very poor, above 100 extremely poor.'
	String get aqi_help_how_calculated_european => 'Hourly European AQI from Open-Meteo (Copernicus CAMS). The overall index is the maximum of the individual indices for PM2.5, PM10, ozone, NO₂, and SO₂. Scale: 0–20 good, 20–40 fair, 40–60 moderate, 60–80 poor, 80–100 very poor, above 100 extremely poor.';

	/// en-US: 'Hourly US AQI from Open-Meteo (Copernicus CAMS). The overall index is the maximum of the individual indices for PM2.5, PM10, ozone, NO₂, SO₂, and CO. Scale: 0–50 good, 51–100 moderate, 101–150 unhealthy for sensitive groups, 151–200 unhealthy, 201–300 very unhealthy, 301–500 hazardous.'
	String get aqi_help_how_calculated_american => 'Hourly US AQI from Open-Meteo (Copernicus CAMS). The overall index is the maximum of the individual indices for PM2.5, PM10, ozone, NO₂, SO₂, and CO. Scale: 0–50 good, 51–100 moderate, 101–150 unhealthy for sensitive groups, 151–200 unhealthy, 201–300 very unhealthy, 301–500 hazardous.';

	/// en-US: 'Highest pollutant level'
	String get aqi_help_dominant => 'Highest pollutant level';

	/// en-US: 'Recommendation'
	String get aqi_help_advice_label => 'Recommendation';

	/// en-US: 'Source: Open-Meteo Air Quality API — ground-level concentrations (~10 m), ~11 km grid.'
	String get aqi_help_source => 'Source: Open-Meteo Air Quality API — ground-level concentrations (~10 m), ~11 km grid.';

	/// en-US: 'For reliable widget updates, disable battery optimization for Rain in app settings'
	String get widget_battery_hint => 'For reliable widget updates, disable battery optimization for Rain in app settings';

	/// en-US: 'Last background refresh'
	String get last_background_refresh => 'Last background refresh';

	/// en-US: 'No background refresh yet'
	String get last_background_refresh_never => 'No background refresh yet';

	/// en-US: 'Last background error'
	String get background_refresh_error => 'Last background error';

	/// en-US: 'Persistent notification'
	String get persistent_notification => 'Persistent notification';

	/// en-US: 'Updated'
	String get last_updated => 'Updated';

	/// en-US: 'Font'
	String get app_font => 'Font';

	/// en-US: 'Barlow Condensed'
	String get font_barlow_condensed => 'Barlow Condensed';

	/// en-US: 'Comfortaa'
	String get font_comfortaa => 'Comfortaa';

	/// en-US: 'DM Sans'
	String get font_dm_sans => 'DM Sans';

	/// en-US: 'Figtree'
	String get font_figtree => 'Figtree';

	/// en-US: 'Fira Sans'
	String get font_fira_sans => 'Fira Sans';

	/// en-US: 'IBM Plex Sans'
	String get font_ibm_plex_sans => 'IBM Plex Sans';

	/// en-US: 'Inter'
	String get font_inter => 'Inter';

	/// en-US: 'Josefin Sans'
	String get font_josefin_sans => 'Josefin Sans';

	/// en-US: 'Kanit'
	String get font_kanit => 'Kanit';

	/// en-US: 'Lato'
	String get font_lato => 'Lato';

	/// en-US: 'Lexend'
	String get font_lexend => 'Lexend';

	/// en-US: 'Manrope'
	String get font_manrope => 'Manrope';

	/// en-US: 'Montserrat'
	String get font_montserrat => 'Montserrat';

	/// en-US: 'Noto Sans'
	String get font_noto_sans => 'Noto Sans';

	/// en-US: 'Nunito'
	String get font_nunito => 'Nunito';

	/// en-US: 'Open Sans'
	String get font_open_sans => 'Open Sans';

	/// en-US: 'Oswald'
	String get font_oswald => 'Oswald';

	/// en-US: 'Outfit'
	String get font_outfit => 'Outfit';

	/// en-US: 'Playfair Display'
	String get font_playfair_display => 'Playfair Display';

	/// en-US: 'Poppins'
	String get font_poppins => 'Poppins';

	/// en-US: 'PT Sans'
	String get font_pt_sans => 'PT Sans';

	/// en-US: 'Quicksand'
	String get font_quicksand => 'Quicksand';

	/// en-US: 'Raleway'
	String get font_raleway => 'Raleway';

	/// en-US: 'Roboto'
	String get font_roboto => 'Roboto';

	/// en-US: 'Rubik'
	String get font_rubik => 'Rubik';

	/// en-US: 'Source Sans 3'
	String get font_source_sans3 => 'Source Sans 3';

	/// en-US: 'Space Grotesk'
	String get font_space_grotesk => 'Space Grotesk';

	/// en-US: 'Platform default'
	String get font_system => 'Platform default';

	/// en-US: 'Ubuntu (app)'
	String get font_ubuntu => 'Ubuntu (app)';

	/// en-US: 'Work Sans'
	String get font_work_sans => 'Work Sans';

	/// en-US: 'Weather icons'
	String get weather_icon_theme => 'Weather icons';

	/// en-US: 'Classic'
	String get weather_icon_classic => 'Classic';

	/// en-US: 'Lowest perceived temperature for the day, combining wind chill, humidity, and solar radiation.'
	String get metric_help_apparent_temperature_min => 'Lowest perceived temperature for the day, combining wind chill, humidity, and solar radiation.';

	/// en-US: 'Highest perceived temperature for the day, combining wind chill, humidity, and solar radiation.'
	String get metric_help_apparent_temperature_max => 'Highest perceived temperature for the day, combining wind chill, humidity, and solar radiation.';

	/// en-US: 'Ultraviolet radiation strength. Higher values mean faster sunburn and greater eye damage risk.'
	String get metric_help_uv_index => 'Ultraviolet radiation strength. Higher values mean faster sunburn and greater eye damage risk.';

	/// en-US: 'Compass direction the wind blows from.'
	String get metric_help_direction => 'Compass direction the wind blows from.';

	/// en-US: 'Average wind speed at 10 m above ground.'
	String get metric_help_wind => 'Average wind speed at 10 m above ground.';

	/// en-US: 'Peak wind speed in short bursts during the period.'
	String get metric_help_wind_gusts => 'Peak wind speed in short bursts during the period.';

	/// en-US: 'Chance that measurable precipitation falls in this hour or day.'
	String get metric_help_precipitation_probability => 'Chance that measurable precipitation falls in this hour or day.';

	/// en-US: 'Liquid rainfall only (does not include snow).'
	String get metric_help_rain => 'Liquid rainfall only (does not include snow).';

	/// en-US: 'Total water from rain and snow (snow shown as water equivalent).'
	String get metric_help_precipitation => 'Total water from rain and snow (snow shown as water equivalent).';

	/// en-US: 'Temperature at which air becomes saturated. Closer to the air temperature means muggier conditions.'
	String get metric_help_dewpoint => 'Temperature at which air becomes saturated. Closer to the air temperature means muggier conditions.';

	/// en-US: 'Perceived temperature at this hour from humidity, wind, and solar radiation.'
	String get metric_help_feels => 'Perceived temperature at this hour from humidity, wind, and solar radiation.';

	/// en-US: 'Farthest horizontal distance at which objects can be seen.'
	String get metric_help_visibility => 'Farthest horizontal distance at which objects can be seen.';

	/// en-US: 'Water evaporating from soil and plants; modelled for the location (1 mm/h ≈ 1 L per m²).'
	String get metric_help_evaporation => 'Water evaporating from soil and plants; modelled for the location (1 mm/h ≈ 1 L per m²).';

	/// en-US: 'Relative humidity at 2 m — moisture in the air as a percent of saturation.'
	String get metric_help_humidity => 'Relative humidity at 2 m — moisture in the air as a percent of saturation.';

	/// en-US: 'Share of the sky covered by clouds (0% clear, 100% overcast).'
	String get metric_help_cloudcover => 'Share of the sky covered by clouds (0% clear, 100% overcast).';

	/// en-US: 'Sea-level air pressure. Falling pressure often signals worsening weather.'
	String get metric_help_pressure => 'Sea-level air pressure. Falling pressure often signals worsening weather.';

	/// en-US: 'Solar energy on a horizontal surface (global horizontal irradiance), averaged over the preceding hour.'
	String get metric_help_shortwave_radiation => 'Solar energy on a horizontal surface (global horizontal irradiance), averaged over the preceding hour.';

	/// en-US: 'Today'
	String get today => 'Today';

	/// en-US: 'Tomorrow'
	String get tomorrow => 'Tomorrow';

	/// en-US: 'Notification days'
	String get notification_weekdays => 'Notification days';

	/// en-US: 'Every day'
	String get notification_weekdays_all => 'Every day';

	/// en-US: 'None'
	String get notification_weekdays_none => 'None';

	/// en-US: '--:--'
	String get time_unavailable => '--:--';

	/// en-US: 'Built with open-source software. Tap a package to read its license.'
	String get license_app_summary => 'Built with open-source software. Tap a package to read its license.';

	/// en-US: 'Dependencies'
	String get license_dependencies => 'Dependencies';

	/// en-US: 'packages'
	String get license_packages => 'packages';

	/// en-US: 'Hide weather charts'
	String get hide_weather_charts => 'Hide weather charts';

	/// en-US: 'Temperature'
	String get temperature => 'Temperature';

	/// en-US: 'Weather charts'
	String get weather_charts => 'Weather charts';

	/// en-US: 'Widget city'
	String get widget_city => 'Widget city';

	/// en-US: 'Current location'
	String get widget_city_main => 'Current location';

	/// en-US: 'Background opacity'
	String get widget_background_opacity => 'Background opacity';

	/// en-US: 'Widget padding'
	String get widget_padding => 'Widget padding';

	/// en-US: 'Widget font'
	String get widget_font => 'Widget font';

	/// en-US: 'System'
	String get widget_font_system => 'System';

	/// en-US: 'Light'
	String get widget_font_light => 'Light';

	/// en-US: 'Medium'
	String get widget_font_medium => 'Medium';

	/// en-US: 'Condensed'
	String get widget_font_condensed => 'Condensed';

	/// en-US: 'Serif'
	String get widget_font_serif => 'Serif';

	/// en-US: 'Monospace'
	String get widget_font_monospace => 'Monospace';

	/// en-US: 'Rain Forecast'
	String get notification_channel_forecast => 'Rain Forecast';

	/// en-US: 'Weather forecast alerts without sound'
	String get notification_channel_forecast_desc => 'Weather forecast alerts without sound';

	/// en-US: 'Rain Forecast (sound)'
	String get notification_channel_forecast_sound => 'Rain Forecast (sound)';

	/// en-US: 'Weather forecast alerts with sound'
	String get notification_channel_forecast_sound_desc => 'Weather forecast alerts with sound';

	/// en-US: 'Rain Current'
	String get notification_channel_persistent => 'Rain Current';

	/// en-US: 'Current weather in the status bar'
	String get notification_channel_persistent_desc => 'Current weather in the status bar';

	/// en-US: 'Edit details'
	String get edit_details => 'Edit details';

	/// en-US: 'Search or long-press the map'
	String get drop_pin_hint => 'Search or long-press the map';

	/// en-US: 'Location permission denied'
	String get location_permission_denied => 'Location permission denied';

	/// en-US: 'Location permission permanently denied. Open settings to allow access.'
	String get location_permission_denied_forever => 'Location permission permanently denied. Open settings to allow access.';

	/// en-US: 'Universal Blue'
	String get radar_palette_default => 'Universal Blue';

	/// en-US: 'A'
	String get alpha => 'A';

	/// en-US: 'Sun'
	String get astro_sun => 'Sun';

	/// en-US: 'Moon'
	String get astro_moon => 'Moon';

	/// en-US: 'Moonrise'
	String get moonrise => 'Moonrise';

	/// en-US: 'Moonset'
	String get moonset => 'Moonset';

	/// en-US: '$phase · $percent%'
	String moon_phase_label({required Object phase, required Object percent}) => '${phase} · ${percent}%';

	/// en-US: 'New moon'
	String get moon_new => 'New moon';

	/// en-US: 'Waxing crescent'
	String get moon_waxing_crescent => 'Waxing crescent';

	/// en-US: 'First quarter'
	String get moon_first_quarter => 'First quarter';

	/// en-US: 'Waxing gibbous'
	String get moon_waxing_gibbous => 'Waxing gibbous';

	/// en-US: 'Full moon'
	String get moon_full => 'Full moon';

	/// en-US: 'Waning gibbous'
	String get moon_waning_gibbous => 'Waning gibbous';

	/// en-US: 'Last quarter'
	String get moon_last_quarter => 'Last quarter';

	/// en-US: 'Waning crescent'
	String get moon_waning_crescent => 'Waning crescent';

	/// en-US: 'Add to home screen'
	String get widget_add => 'Add to home screen';

	/// en-US: 'Updates'
	String get widget_updates => 'Updates';
}

/// The flat map containing all translations for locale <en-US>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'no_inter' => 'No Internet',
			'edit_city_hint' => 'Edit city information',
			'location_not_found' => 'Unable to determine your location',
			'mi' => 'mi',
			'next' => 'Next',
			'discard' => 'Discard',
			'east' => 'East',
			'time_end' => 'End time',
			'hourly_variables' => 'Hourly weather variables',
			'uv_index' => 'UV-index',
			'clear_sky' => 'Clear sky',
			'k_24' => '24-hour',
			'no_weather_card' => 'Add a city',
			'drizzle' => 'Drizzle',
			'humidity' => 'Humidity',
			'telegram' => 'Telegram',
			'functions' => 'Functions',
			'cities' => 'Cities',
			'southeast' => 'Southeast',
			'validate_number' => 'Please enter a valid number',
			'city' => 'City',
			'uv_high' => 'High',
			'time' => 'Time in the city',
			'uv_low' => 'Low',
			'name3' => 'Contact Us',
			'apparent_temperature_min' => 'Minimum apparent temperature',
			'direction' => 'Direction',
			'heavy_rains' => 'Rain showers',
			'apparent_temperature_max' => 'Maximum apparent temperature',
			'k_12' => '12-hour',
			'discord' => 'Discord',
			'discard_changes' => 'Are you sure you want to discard your changes?',
			'notifications' => 'Notifications',
			'notification_sound' => 'Notification sound',
			'mph' => 'mph',
			'west' => 'West',
			'validate90' => 'Value must be between -90 and 90',
			'name2' => 'Convenient Design',
			'feels' => 'Feels',
			'precipitation_probability' => 'Precipitation probability',
			'license' => 'Licenses',
			'reload_widget' => 'Reload widgets',
			'reload_widget_success' => 'Widgets reloaded',
			'reload_widget_failed' => 'Could not reload widgets',
			'widget_background_light' => 'Widget background (light)',
			'widget_background_dark' => 'Widget background (dark)',
			'widget_background_transparent' => 'Transparent',
			'widget_text_light' => 'Widget text (light)',
			'widget_text_dark' => 'Widget text (dark)',
			'reset_to_material_you' => 'Reset to Material You',
			'reset_all_widget_colors' => 'Reset all widget colors',
			'reset_all_widget_colors_success' => 'Widget colors reset',
			'large_element' => 'Large weather display',
			'unsaved_changes' => 'Unsaved changes',
			'drizzling_rain' => 'Freezing Drizzle',
			'cloudy' => 'Cloudy',
			'widget' => 'Widget',
			'widget_battery' => 'Battery usage',
			'widget_material_you_compact' => 'Material You forecast (1×1)',
			'widget_material_you_current' => 'Material You current weather',
			'widget_material_you_clock' => 'Material You clock & day',
			'precipitation' => 'Precipitation',
			'delete' => 'Delete',
			'deleted_cache_store' => 'Clearing the cache',
			'map' => 'Map',
			'description3' => 'If you encounter any issues, please contact us via email or in the application reviews.',
			'north' => 'North',
			'measurements' => 'System of measures',
			'start' => 'Get Started',
			'settings_full' => 'Settings',
			'high' => 'High',
			'daily_variables' => 'Daily weather variables',
			'low' => 'Low',
			'thunderstorm' => 'Thunderstorm',
			'version' => 'Application version',
			'project' => 'Project on',
			'amoled_theme' => 'AMOLED-theme',
			'deleted_card_weather_query' => 'Are you sure you want to delete the city?',
			'northeast' => 'Northeast',
			'fog' => 'Fog',
			'description2' => 'All navigation is designed to interact with the application as conveniently and quickly as possible.',
			'mm' => 'mm',
			'search_city' => 'Find your city',
			'weather_more' => '12-day weather forecast',
			'round_degree' => 'Round degrees',
			'w_m2' => 'W/m2',
			'create_city_hint' => 'Search or enter city data manually',
			'validate_name' => 'Please enter the name',
			'sunrise' => 'Sunrise',
			'km' => 'km',
			'district' => 'District',
			'southwest' => 'Southwest',
			'degrees' => 'Degrees',
			'clear_cache_store' => 'Clear cache',
			'skip' => 'Skip',
			'h_pa' => 'hPa',
			'appearance' => 'Appearance',
			'time_start' => 'Start time',
			'kph' => 'km/h',
			'deleted_cache_store_query' => 'Are you sure you want to clear the cache?',
			'groups' => 'Our groups',
			'system' => 'System',
			'sunset' => 'Sunset',
			'day_length' => ({required Object hours, required Object minutes}) => 'Day length · ${hours}h ${minutes}m',
			'dewpoint' => 'Dewpoint',
			'shortwave_radiation' => 'Shortwave radiation',
			'language' => 'Language',
			'hide_map' => 'Hide map',
			'cancel' => 'Cancel',
			'close' => 'Close',
			'loading' => 'Loading...',
			'timeformat' => 'Time format',
			'lat' => 'Latitude',
			'data' => 'Data',
			'visibility' => 'Visibility',
			'deleted_card_weather' => 'Deleting a city',
			'celsius' => 'Celsius',
			'no_location' => 'Enable the location service to get weather data for the current location.',
			'create' => 'Create',
			'edit' => 'Edit',
			'search' => 'Search...',
			'uv_extreme' => 'Extreme',
			'light' => 'Light',
			'cloudcover' => 'Cloudcover',
			'uv_very_high' => 'Very high',
			'snow' => 'Snow',
			'done' => 'Done',
			'theme' => 'Theme',
			'name' => 'Weather',
			'time_range' => 'Frequency (in hours)',
			'about_app' => 'About the app',
			'save' => 'Save',
			'evaporation' => 'Evapotranspiration',
			'freezing_rain' => 'Freezing Rain',
			'uv_average' => 'Moderate',
			'reset_color' => 'Reset to default',
			'metric' => 'Metric',
			'overcast' => 'Overcast',
			'pressure' => 'Pressure',
			'inch' => 'inch',
			'imperial' => 'Imperial',
			'location' => 'Location',
			'error_occurred' => 'An error occurred',
			'validate_value' => 'Please enter a value',
			'lon' => 'Longitude',
			'wind' => 'Wind',
			'normal' => 'Normal',
			'dark' => 'Dark',
			'settings' => 'Set.',
			'south' => 'South',
			'windgusts' => 'Gust',
			'northwest' => 'Northwest',
			'open_meteo' => 'Data by Open-Meteo (CC-BY 4.0)',
			'open_street_map_contributors' => 'OpenStreetMap contributors',
			'radar' => 'Radar',
			'radar_nowcast' => 'Nowcast',
			'radar_attribution' => 'Radar by LibreWXR (CC-BY 4.0)',
			'radar_layers' => 'Layers',
			'radar_play' => 'Play',
			'radar_arrows' => 'Motion arrows',
			'radar_cells' => 'Storm cells',
			'radar_lightning' => 'Lightning',
			'radar_alerts' => 'Weather alerts',
			'radar_satellite' => 'Satellite',
			'radar_coverage' => 'Radar coverage',
			'radar_palette' => 'Radar palette',
			'radar_smooth' => 'Smooth radar',
			'radar_snow' => 'Snow colors',
			'radar_alert_expires' => 'Expires',
			'radar_alert_hazards' => 'Hazards',
			'radar_hazard_marine' => 'Marine',
			'radar_hazard_flood' => 'Flood',
			'radar_hazard_thunderstorm' => 'Thunderstorm',
			'radar_hazard_winter' => 'Winter',
			'radar_hazard_wind' => 'Wind',
			'radar_hazard_fire' => 'Fire',
			'radar_hazard_heat' => 'Heat',
			'radar_hazard_fog' => 'Fog',
			'radar_hazard_air_quality' => 'Air quality',
			'radar_alert_status_expected' => 'Expected',
			'radar_alert_status_active' => 'Active',
			'radar_alert_status_expired' => 'Expired',
			'radar_alert_open' => 'View full alert',
			'radar_alert_open_source' => 'Open source alert',
			'radar_alert_disclaimer' => 'Decision-support only — not a substitute for official warnings from your national weather service.',
			'radar_lightning_attribution' => 'Lightning: NOAA GOES-R GLM / EUMETSAT MTG LI',
			'radar_data_sources' => 'LibreWXR data sources',
			'radar_data_sources_note' => 'Some composites CC-BY-SA — see data sources',
			'radar_cell_dbz' => 'Max dBZ',
			'radar_cell_speed' => 'Motion',
			'radar_lightning_energy' => 'Energy',
			'rain' => 'Rain',
			'mm_hg' => 'mmHg',
			'validate180' => 'Value must be between -180 and 180',
			'description' => 'Weather application with an up-to-date forecast for each hour, day, and week for any location.',
			'fahrenheit' => 'Fahrenheit',
			'm_s' => 'm/s',
			'material_color' => 'Dynamic colors',
			'color_palette' => 'Color palette',
			'color_palette_purple' => 'Purple',
			'color_palette_blue' => 'Blue',
			'color_palette_teal' => 'Teal',
			'color_palette_green' => 'Green',
			'color_palette_orange' => 'Orange',
			'color_palette_red' => 'Red',
			'color_palette_pink' => 'Pink',
			'color_palette_cyan' => 'Cyan',
			'color_palette_indigo' => 'Indigo',
			'color_palette_sky' => 'Sky',
			'color_palette_mint' => 'Mint',
			'color_palette_lime' => 'Lime',
			'color_palette_amber' => 'Amber',
			'color_palette_coral' => 'Coral',
			'color_palette_crimson' => 'Crimson',
			'color_palette_rose' => 'Rose',
			'color_palette_brown' => 'Brown',
			'color_palette_slate' => 'Slate',
			'color_palette_navy' => 'Navy',
			'color_palette_gold' => 'Gold',
			'color_palette_grape' => 'Grape',
			'color_palette_forest' => 'Forest',
			'color_palette_turquoise' => 'Turquoise',
			'color_palette_violet' => 'Violet',
			'color_palette_lavender' => 'Lavender',
			'color_palette_lilac' => 'Lilac',
			'color_palette_orchid' => 'Orchid',
			'color_palette_magenta' => 'Magenta',
			'color_palette_raspberry' => 'Raspberry',
			'color_palette_wine' => 'Wine',
			'color_palette_maroon' => 'Maroon',
			'color_palette_peach' => 'Peach',
			'color_palette_copper' => 'Copper',
			'color_palette_yellow' => 'Yellow',
			'color_palette_olive' => 'Olive',
			'color_palette_sage' => 'Sage',
			'color_palette_emerald' => 'Emerald',
			'color_palette_jade' => 'Jade',
			'color_palette_aqua' => 'Aqua',
			'color_palette_azure' => 'Azure',
			'color_palette_cobalt' => 'Cobalt',
			'color_palette_midnight' => 'Midnight',
			'color_palette_charcoal' => 'Charcoal',
			'color_palette_sand' => 'Sand',
			'confirm' => 'Confirm',
			'no_results' => 'No results',
			'cities_load_error' => 'Failed to load cities',
			'city_not_found' => 'City not found',
			'retry' => 'Retry',
			'air_quality' => 'Air quality',
			'aqi_standard' => 'AQI standard',
			'aqi_european' => 'European AQI',
			'aqi_american' => 'US AQI',
			'aqi_good' => 'Good',
			'aqi_fair' => 'Fair',
			'aqi_moderate' => 'Moderate',
			'aqi_poor' => 'Poor',
			'aqi_very_poor' => 'Very poor',
			'aqi_extremely_poor' => 'Extremely poor',
			'aqi_unhealthy_sensitive' => 'Unhealthy for sensitive groups',
			'aqi_unhealthy' => 'Unhealthy',
			'aqi_very_unhealthy' => 'Very unhealthy',
			'aqi_hazardous' => 'Hazardous',
			'pm25' => 'PM2.5',
			'pm10' => 'PM10',
			'ozone' => 'O₃',
			'co' => 'CO',
			'no2' => 'NO₂',
			'so2' => 'SO₂',
			'pollutants' => 'Pollutants',
			'european' => 'European',
			'american' => 'American',
			'aqi_advice_good' => 'Great air for outdoor activities.',
			'aqi_advice_fair' => 'Generally fine. Sensitive people may want to limit long outdoor exertion.',
			'aqi_advice_moderate' => 'Sensitive groups should reduce prolonged time outdoors.',
			'aqi_advice_poor' => 'Limit outdoor activity, especially if you are sensitive to air pollution.',
			'aqi_advice_very_poor' => 'Avoid prolonged outdoor exertion. Everyone may feel health effects.',
			'aqi_advice_extremely_poor' => 'Stay indoors if possible. Outdoor activity is not recommended.',
			'aqi_help_how_calculated_european' => 'Hourly European AQI from Open-Meteo (Copernicus CAMS). The overall index is the maximum of the individual indices for PM2.5, PM10, ozone, NO₂, and SO₂. Scale: 0–20 good, 20–40 fair, 40–60 moderate, 60–80 poor, 80–100 very poor, above 100 extremely poor.',
			'aqi_help_how_calculated_american' => 'Hourly US AQI from Open-Meteo (Copernicus CAMS). The overall index is the maximum of the individual indices for PM2.5, PM10, ozone, NO₂, SO₂, and CO. Scale: 0–50 good, 51–100 moderate, 101–150 unhealthy for sensitive groups, 151–200 unhealthy, 201–300 very unhealthy, 301–500 hazardous.',
			'aqi_help_dominant' => 'Highest pollutant level',
			'aqi_help_advice_label' => 'Recommendation',
			'aqi_help_source' => 'Source: Open-Meteo Air Quality API — ground-level concentrations (~10 m), ~11 km grid.',
			'widget_battery_hint' => 'For reliable widget updates, disable battery optimization for Rain in app settings',
			'last_background_refresh' => 'Last background refresh',
			'last_background_refresh_never' => 'No background refresh yet',
			'background_refresh_error' => 'Last background error',
			'persistent_notification' => 'Persistent notification',
			'last_updated' => 'Updated',
			'app_font' => 'Font',
			'font_barlow_condensed' => 'Barlow Condensed',
			'font_comfortaa' => 'Comfortaa',
			'font_dm_sans' => 'DM Sans',
			'font_figtree' => 'Figtree',
			'font_fira_sans' => 'Fira Sans',
			'font_ibm_plex_sans' => 'IBM Plex Sans',
			'font_inter' => 'Inter',
			'font_josefin_sans' => 'Josefin Sans',
			'font_kanit' => 'Kanit',
			'font_lato' => 'Lato',
			'font_lexend' => 'Lexend',
			'font_manrope' => 'Manrope',
			'font_montserrat' => 'Montserrat',
			'font_noto_sans' => 'Noto Sans',
			'font_nunito' => 'Nunito',
			'font_open_sans' => 'Open Sans',
			'font_oswald' => 'Oswald',
			'font_outfit' => 'Outfit',
			'font_playfair_display' => 'Playfair Display',
			'font_poppins' => 'Poppins',
			'font_pt_sans' => 'PT Sans',
			'font_quicksand' => 'Quicksand',
			'font_raleway' => 'Raleway',
			'font_roboto' => 'Roboto',
			'font_rubik' => 'Rubik',
			'font_source_sans3' => 'Source Sans 3',
			'font_space_grotesk' => 'Space Grotesk',
			'font_system' => 'Platform default',
			'font_ubuntu' => 'Ubuntu (app)',
			'font_work_sans' => 'Work Sans',
			'weather_icon_theme' => 'Weather icons',
			'weather_icon_classic' => 'Classic',
			'metric_help_apparent_temperature_min' => 'Lowest perceived temperature for the day, combining wind chill, humidity, and solar radiation.',
			'metric_help_apparent_temperature_max' => 'Highest perceived temperature for the day, combining wind chill, humidity, and solar radiation.',
			'metric_help_uv_index' => 'Ultraviolet radiation strength. Higher values mean faster sunburn and greater eye damage risk.',
			'metric_help_direction' => 'Compass direction the wind blows from.',
			'metric_help_wind' => 'Average wind speed at 10 m above ground.',
			'metric_help_wind_gusts' => 'Peak wind speed in short bursts during the period.',
			'metric_help_precipitation_probability' => 'Chance that measurable precipitation falls in this hour or day.',
			'metric_help_rain' => 'Liquid rainfall only (does not include snow).',
			'metric_help_precipitation' => 'Total water from rain and snow (snow shown as water equivalent).',
			'metric_help_dewpoint' => 'Temperature at which air becomes saturated. Closer to the air temperature means muggier conditions.',
			'metric_help_feels' => 'Perceived temperature at this hour from humidity, wind, and solar radiation.',
			'metric_help_visibility' => 'Farthest horizontal distance at which objects can be seen.',
			'metric_help_evaporation' => 'Water evaporating from soil and plants; modelled for the location (1 mm/h ≈ 1 L per m²).',
			'metric_help_humidity' => 'Relative humidity at 2 m — moisture in the air as a percent of saturation.',
			'metric_help_cloudcover' => 'Share of the sky covered by clouds (0% clear, 100% overcast).',
			'metric_help_pressure' => 'Sea-level air pressure. Falling pressure often signals worsening weather.',
			'metric_help_shortwave_radiation' => 'Solar energy on a horizontal surface (global horizontal irradiance), averaged over the preceding hour.',
			'today' => 'Today',
			'tomorrow' => 'Tomorrow',
			'notification_weekdays' => 'Notification days',
			'notification_weekdays_all' => 'Every day',
			'notification_weekdays_none' => 'None',
			'time_unavailable' => '--:--',
			'license_app_summary' => 'Built with open-source software. Tap a package to read its license.',
			'license_dependencies' => 'Dependencies',
			'license_packages' => 'packages',
			'hide_weather_charts' => 'Hide weather charts',
			'temperature' => 'Temperature',
			'weather_charts' => 'Weather charts',
			'widget_city' => 'Widget city',
			'widget_city_main' => 'Current location',
			'widget_background_opacity' => 'Background opacity',
			'widget_padding' => 'Widget padding',
			'widget_font' => 'Widget font',
			'widget_font_system' => 'System',
			'widget_font_light' => 'Light',
			'widget_font_medium' => 'Medium',
			'widget_font_condensed' => 'Condensed',
			'widget_font_serif' => 'Serif',
			'widget_font_monospace' => 'Monospace',
			'notification_channel_forecast' => 'Rain Forecast',
			'notification_channel_forecast_desc' => 'Weather forecast alerts without sound',
			'notification_channel_forecast_sound' => 'Rain Forecast (sound)',
			'notification_channel_forecast_sound_desc' => 'Weather forecast alerts with sound',
			'notification_channel_persistent' => 'Rain Current',
			'notification_channel_persistent_desc' => 'Current weather in the status bar',
			'edit_details' => 'Edit details',
			'drop_pin_hint' => 'Search or long-press the map',
			'location_permission_denied' => 'Location permission denied',
			'location_permission_denied_forever' => 'Location permission permanently denied. Open settings to allow access.',
			'radar_palette_default' => 'Universal Blue',
			'alpha' => 'A',
			'astro_sun' => 'Sun',
			'astro_moon' => 'Moon',
			'moonrise' => 'Moonrise',
			'moonset' => 'Moonset',
			'moon_phase_label' => ({required Object phase, required Object percent}) => '${phase} · ${percent}%',
			'moon_new' => 'New moon',
			'moon_waxing_crescent' => 'Waxing crescent',
			'moon_first_quarter' => 'First quarter',
			'moon_waxing_gibbous' => 'Waxing gibbous',
			'moon_full' => 'Full moon',
			'moon_waning_gibbous' => 'Waning gibbous',
			'moon_last_quarter' => 'Last quarter',
			'moon_waning_crescent' => 'Waning crescent',
			'widget_add' => 'Add to home screen',
			'widget_updates' => 'Updates',
			_ => null,
		};
	}
}
