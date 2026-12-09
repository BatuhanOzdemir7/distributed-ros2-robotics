# Ekip Katkı Kuralları

## Branch ve PR

- Branch adını T&lt;id&gt;-kisa-aciklama biçiminde verin; örnek: T03-gazebo-world.
- PR'ı main branch'ine açın, ilgili T&lt;id&gt;'yi başlıkta ve açıklamada belirtin, Done tanımı kutularını tamamlayın.
- CI, PR branch adını ve görev ID'sinin PR başlığı ile açıklamasında bulunmasını denetler.
- Merge öncesinde CI başarılı olmalı ve ekipten en az bir kişi review onayı vermelidir.
- GitHub main ruleset'inde PR zorunluluğu, en az 1 onay ve ROS 2 Jazzy CI / Build and test workspace status check'i zorunlu tutulmalıdır.

## Haftalık toplantı güncellemesi

Her ekip üyesi kısa olarak şu üç maddeyi paylaşır:

- Biten:
- Engellenen:
- Sonraki:

## Rosbag adlandırma

Deney kayıtlarını E&lt;id&gt;_&lt;koşul&gt;_&lt;tekrar&gt;.mcap biçiminde adlandırın. Örnek:
E5_loss5_qos_reliable_r01.mcap. Büyük rosbag ve CSV çıktıları Git'e eklenmez;
çıktıları experiments/results/ altında tutun.

## Paket sahipliği

| Sorumlu | Paketler / alanlar |
| --- | --- |
| K1 | robot_bringup, robot_metrics |
| K2 | robot_sim, robot_perception |
| K3 | robot_localization_config (source path: src/robot_localization) |
| K4 | robot_nav |
| K5 | DDS ve middleware profilleri; docker/dds/ |
| K6 | robot_safety |
| Ortak | robot_interfaces mesaj sözleşmesi; alanlar ekipçe kararlaştırılır |
