import 'package:flutter_test/flutter_test.dart';
import 'package:styletrace/craft_guides.dart';
import 'package:styletrace/fit_guides.dart';
import 'package:styletrace/hairstyle_catalog.dart';
import 'package:styletrace/models.dart';
import 'package:styletrace/seed_data.dart';

void main() {
  test('每套工艺都有阶段、检查点与补救方案', () {
    for (final CraftGuide guide in craftGuides.values) {
      expect(guide.steps, isNotEmpty, reason: guide.id);
      for (final CraftStep step in guide.steps) {
        expect(step.title, isNotEmpty, reason: guide.id);
        expect(step.action.length, greaterThan(12), reason: step.title);
        expect(step.checkpoint, isNotEmpty, reason: step.title);
        expect(step.rescue, isNotEmpty, reason: step.title);
        expect(step.seconds, greaterThan(0), reason: step.title);
      }
    }
  });

  test('发型库中的每款发型都能匹配到工艺路线', () {
    for (final Hairstyle hairstyle in hairstyleLibrary) {
      final CraftGuide guide = guideForHairstyle(hairstyle);
      expect(guide.steps, isNotEmpty, reason: hairstyle.name);
      expect(hairstyle.faceShapes, isNotEmpty, reason: hairstyle.name);
      expect(hairstyle.headShapes, isNotEmpty, reason: hairstyle.name);
      expect(hairstyle.textures, isNotEmpty, reason: hairstyle.name);
    }
  });

  test('脸型与头型档案完整，且与发型标签一致', () {
    expect(faceShapeProfiles.length, 6);
    expect(headShapeProfiles.length, 6);
    expect(textureProfiles.length, 5);
    for (final FaceShapeProfile profile in faceShapeProfiles) {
      expect(profile.works, isNotEmpty, reason: profile.name);
      expect(profile.avoid, isNotEmpty, reason: profile.name);
      expect(faceShapeNames.contains(profile.name), isTrue);
    }
    for (final HeadShapeProfile profile in headShapeProfiles) {
      expect(profile.solutions, isNotEmpty, reason: profile.name);
      expect(headShapeNames.contains(profile.name), isTrue);
    }
  });

  test('通用细节清单覆盖全部制作阶段', () {
    expect(detailStages.length, 7);
    for (final DetailStage stage in detailStages) {
      expect(stage.points.length, greaterThanOrEqualTo(5));
      for (final DetailPoint point in stage.points) {
        expect(point.title, isNotEmpty);
        expect(point.why, isNotEmpty);
        expect(point.check, isNotEmpty);
      }
    }
    for (final CraftPhase phase in CraftPhase.values) {
      expect(detailStageForPhase(phase), isNotNull, reason: phase.name);
    }
  });

  test('目录里的发型都能通过别名解析到工艺路线', () {
    for (final Hairstyle hairstyle in catalogHairstyles) {
      final CraftGuide guide = guideForHairstyle(hairstyle);
      expect(guide.steps, isNotEmpty, reason: hairstyle.craftKey);
    }
  });
}
