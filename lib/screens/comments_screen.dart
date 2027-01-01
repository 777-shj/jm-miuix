import 'package:flutter/widgets.dart';
import 'package:jmcomic3/miuix/miuix.dart';
import 'package:jmcomic3/configs/login.dart';
import 'package:jmcomic3/l10n/app_localizations.dart';

import 'components/comic_comments_list.dart';
import 'components/right_click_pop.dart';

class CommentsScreen extends StatefulWidget {
  const CommentsScreen({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  var _idx = 0;

  @override
  Widget build(BuildContext context) {
    return rightClickPop(child: buildScreen(context), context: context);
  }

  Widget buildScreen(BuildContext context) {
    return MiuixScaffold(
      topBar: MiuixSmallTopAppBar(title: context.l10n.discussion),
      body: _body(),
    );
  }

  Widget _body() {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 840),
        child: Column(
          children: [
            MiuixTabRow(
              labels: [
                context.l10n.allComments,
                context.l10n.myComments,
              ],
              selectedIndex: _idx,
              onSelected: (v) {
                setState(() {
                  _idx = v;
                });
              },
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: _idx == 0
                    ? const ComicCommentsList(
                        mode: "manhua",
                        aid: null,
                        gotoComic: true,
                      )
                    : const SelfCommentList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SelfCommentList extends StatefulWidget {
  const SelfCommentList({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _SelfCommentListState();
}

class _SelfCommentListState extends State<SelfCommentList> {
  @override
  void initState() {
    loginEvent.subscribe(_setState);
    super.initState();
  }

  @override
  void dispose() {
    loginEvent.unsubscribe(_setState);
    super.dispose();
  }

  void _setState(_) {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loginStatus == LoginStatus.loginSuccess) {
      return ComicCommentsList(
        mode: "manhua",
        aid: null,
        gotoComic: true,
        uid: selfInfo.uid,
      );
    }
    final c = MiuixTheme.colorsOf(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.l10n.tipLoginRequired,
              style: MiuixTextStyles.body1.copyWith(
                color: c.onBackgroundVariant,
              ),
            ),
            const SizedBox(height: 12),
            MiuixButton(
              onClick: () async {
                await ensureJwtAccess(
                  context,
                  feature: context.l10n.tipMyCommentsNeedLogin,
                );
              },
              label: context.l10n.goLogin,
            ),
          ],
        ),
      ),
    );
  }
}
