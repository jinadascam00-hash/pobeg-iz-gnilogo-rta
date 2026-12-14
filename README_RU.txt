ПОБЕГ ИЗ ГНИЛОГО РТА — проект для Godot Android Editor

Для сборки прямо на Android-телефоне:
1. Установи Godot Engine из Google Play или с официальной страницы https://godotengine.org/download/android/.
2. Распакуй этот ZIP в папку Downloads/GnilyRot.
3. Открой Godot Android Editor и дай разрешение на доступ к файлам.
4. В Project Manager выбери Import и укажи папку GnilyRot, где лежит project.godot.
5. Открой проект. Если редактор предложит обновить/импортировать проект — дождись окончания.
6. В меню Project открой Export, добавь Android preset (Add… > Android).
7. Для обычного APK выбери APK, не AAB. Не включай Gradle / Use Gradle Build (если такой пункт отображается).
8. Нажми Export Project и сохрани файл в Downloads/Pobeg_Gnilogo_Rta.apk.
9. Открой APK из Downloads и подтверди установку, если Android спросит.

Важно:
- Официальная документация Godot сообщает, что Android Editor умеет создавать, разрабатывать и экспортировать проекты на самом Android; для обычного экспорта из Android Editor не нужно отдельно устанавливать JDK и Android SDK.
- Gradle-сборка — отдельный режим и может потребовать дополнительную среду сборки; для этого проекта используй обычный APK export.
- Интерфейс Android Editor пока экспериментальный и не полностью адаптирован под телефоны.
- Это игровой прототип. После импорта обязательно запусти Play и проверь работу; если появится ошибка, пришли скриншот.
- Лицо Бауэра находится в assets/bauer_face_texture.jpg.
