/// Compatibility export. Radar entities live in the domain layer.
library;

export 'package:rain/domain/entities/radar.dart';
export 'package:rain/data/mappers/librewxr_mapper.dart'
    show
        isSafeLibreWxrFramePath,
        radarAlertsFromGeoJson,
        radarLightningFromGeoJson,
        radarMapsFromJson,
        radarStormCellsFromGeoJson,
        sanitizeLibreWxrHost;
