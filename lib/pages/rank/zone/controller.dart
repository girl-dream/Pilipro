import 'package:PiliPro/http/loading_state.dart';
import 'package:PiliPro/http/video.dart';
import 'package:PiliPro/pages/common/common_list_controller.dart';

class ZoneController extends CommonListController {
  ZoneController({this.rid, this.seasonType});

  final int? rid;
  final int? seasonType;

  @override
  void onInit() {
    super.onInit();
    queryData();
  }

  @override
  Future<LoadingState> customGetData() => rid != null
      ? VideoHttp.getRankVideoList(rid!)
      : seasonType == 1
      ? VideoHttp.pgcRankList(seasonType: seasonType!)
      : VideoHttp.pgcSeasonRankList(seasonType: seasonType!);
}
