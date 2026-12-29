# 30 решений для «Белочки»

Это проектные выводы и собственные параметры игры. Для GDC изучены описания докладов, для сообществ и статей использованы доступные выдержки. [Тред в X](https://x.com/jasondeheras/status/1385103490670731272) прочитан через Thread Reader. В части решений сохранено поведение 1.1.0.

| № | Риск | Решение | Материал |
|---|---|---|---|
| 1 | Жук теряется на фоне травы | Сохранить контрастный панцирь и один основной силуэт. | [r/gamedev](https://www.reddit.com/r/gamedev/comments/1y7tx43/redrawing_19_enemies_taught_me_that_detail_and/) |
| 2 | Мелкие звери похожи | Различать сову, осу, крота и ежа по крыльям, рисунку и контуру. Проверять в маленьком кадре. | [r/gamedev](https://www.reddit.com/r/gamedev/comments/1y7tx43/redrawing_19_enemies_taught_me_that_detail_and/) |
| 3 | Нажатие на краю не успевает до отрыва | Сохранить 130 мс на поздний прыжок. | [r/godot](https://www.reddit.com/r/godot/comments/zxf1bw) |
| 4 | Ранний прыжок перед посадкой теряется | Оставить 150 мс буфера и отдельный тест. | [r/godot](https://www.reddit.com/r/godot/comments/zxf1bw) |
| 5 | Детальный пейзаж конкурирует с героем | Приглушить пейзаж второй главы в шейдере. | [r/indiegames](https://www.reddit.com/r/indiegames/comments/1me2cmt) |
| 6 | Игроку сложно отделить землю от декора | Высокий контраст действует только на задник. | [r/indiegames](https://www.reddit.com/r/indiegames/comments/1me2cmt) |
| 7 | Незнакомый лёд на опасном отрезке | Показать скользкую поверхность до встречи с ежом. | [r/gamedesign](https://www.reddit.com/r/gamedesign/comments/jft7wy) |
| 8 | Освоенная механика исчезает | Повторить ветер и скольжение в последней главе. | [r/gamedesign](https://www.reddit.com/r/gamedesign/comments/jft7wy) |
| 9 | Хвост жёстко разворачивается вместе с туловищем | Сохранить упругость основания и отставание кончика. | [r/animation](https://www.reddit.com/r/animation/comments/yh8wcx) |
| 10 | Поза обрывается в момент торможения | Дать хвосту гасить остаточное движение после рывка. | [r/animation](https://www.reddit.com/r/animation/comments/yh8wcx) |
| 11 | Повторное нажатие можно перепутать с прыжком у стены | Сначала проверять стену, затем воздушный рывок. | [Дневник Tooster](https://tooster.itch.io/chapter-01/devlog/560384/input-buffering-coyote-time) |
| 12 | Игрок не видит впереди края | Смещать точку обзора по скорости бега. | [GDC · Scroll Back](https://www.gdcvault.com/play/1022244/Scroll-Back-The-Theory-and) |
| 13 | Камера поднимается с героем | Удерживать нижнюю границу надёжно ниже площадки и тестировать запас. | [GDC · Scroll Back](https://www.gdcvault.com/play/1022244/Scroll-Back-The-Theory-and) |
| 14 | Непонятно, работает ли способность отдельно | Проверить одиночный рывок отдельно от полного прохождения. | [Game Developer · Chicken Wiggle](https://www.gamedeveloper.com/design/making-a-game-maker-hatching-chicken-wiggle-128035-) |
| 15 | Новые механики ломают старый путь | Прогнать маршрут ввода по всем сценам с противниками. | [Game Developer · Chicken Wiggle](https://www.gamedeveloper.com/design/making-a-game-maker-hatching-chicken-wiggle-128035-) |
| 16 | Слишком много мелких эффектов на телефоне | В экономном режиме сокращать число частиц и отключать атмосферные слои. | [Godot · GPU](https://docs.godotengine.org/en/4.5/tutorials/performance/gpu_optimization.html) |
| 17 | Кадры тратятся на неизменный пейзаж | В фоне перерисовывать только при изменившемся прямоугольнике обзора. | [Godot · GPU](https://docs.godotengine.org/en/4.5/tutorials/performance/gpu_optimization.html) |
| 18 | Спокойная музыка не меняется при угрозе | Добавить отдельный слой ударных на той же сетке долей. | [Game Developer · Adaptive music](https://www.gamedeveloper.com/audio/adaptive-music-in-competitive-games) |
| 19 | Резкое включение музыки отвлекает | Плавно вводить слой и медленнее убирать. | [Game Developer · Adaptive music](https://www.gamedeveloper.com/audio/adaptive-music-in-competitive-games) |
| 20 | События не оставляют следа | Показывать спасённых птиц в дупле, а результаты на карте. | [GDC · дизайн уровней](https://gdcvault.com/play/1024307/) |
| 21 | Вертикальные ответвления скучны при повторе | Распределить печати и листья между разными ветками. | [GDC · дизайн уровней](https://gdcvault.com/play/1024307/) |
| 22 | Привязка к одной клавиатуре | Сохранить игровые действия при смене трёх раскладок. | [Godot · InputMap](https://docs.godotengine.org/en/4.5/classes/class_inputmap.html) |
| 23 | Неудобная навигация на геймпаде | Добавить стик, крестовину, A и Start в InputMap. | [Godot · InputMap](https://docs.godotengine.org/en/4.5/classes/class_inputmap.html) |
| 24 | Обновление может потерять прогресс | Оставить имя проекта, секции и ключи старых сохранений. | [Godot · Web](https://docs.godotengine.org/en/4.5/tutorials/export/exporting_for_web.html) |
| 25 | Размещение на статическом хостинге | Оставить однопоточный Web и проверить экспортированный пакет. | [Godot · Web](https://docs.godotengine.org/en/4.5/tutorials/export/exporting_for_web.html) |
| 26 | Изменённая физика влияет на траекторию | Проверять высоту вершины и длительность планирования. | [Game Developer · Designing a 2D Jump](https://www.gamedeveloper.com/design/designing-a-2d-jump) |
| 27 | Рывок может позволить бесконечный полёт | Одно ускорение после отрыва, повтор проверен автотестом. | [Game Developer · Designing a 2D Jump](https://www.gamedeveloper.com/design/designing-a-2d-jump) |
| 28 | Эффект скрывает начало атаки | Привязать силуэт и контакт к одной позиции при пикировании. | [X · Jason de Heras (архив)](https://threadreaderapp.com/thread/1385103490670731272) |
| 29 | Игрок отключил звук | Дублировать активную фазу позой и знаком опасности. | [X · Jason de Heras (архив)](https://threadreaderapp.com/thread/1385103490670731272) |
| 30 | Меню скрывает выход на широком телефоне | Вписывать панель в доступную область, проверять границы каждой кнопки. | [Godot · размеры экрана](https://docs.godotengine.org/en/4.5/tutorials/rendering/multiple_resolutions.html) |
