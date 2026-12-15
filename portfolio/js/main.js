
// ==========================================
// 1. ПЕРЕКЛЮЧЕНИЕ СВЕТЛОЙ И ТЁМНОЙ ТЕМЫ
// ==========================================

const themeButton = document.querySelector(".theme-toggle");
const themeIcon = document.querySelector(".theme-icon");
const themeLabel = document.querySelector(".theme-label");

function setTheme(isDark) {
    document.body.classList.toggle("dark-theme", isDark);

    themeIcon.textContent = isDark ? "☀" : "☾";
    themeLabel.textContent = isDark ? "Светлая тема" : "Тёмная тема";

    themeButton.setAttribute(
        "aria-label",
        isDark ? "Включить светлую тему" : "Включить тёмную тему"
    );

    // Сохраняем выбранную тему
    localStorage.setItem(
        "eva-portfolio-theme",
        isDark ? "dark" : "light"
    );
}

// Загружаем сохранённую тему
const savedTheme = localStorage.getItem("eva-portfolio-theme");

setTheme(savedTheme === "dark");

// Обработчик переключения темы
themeButton.addEventListener("click", () => {
    const isDark = document.body.classList.contains("dark-theme");
    setTheme(!isDark);
});


// ==========================================
// 2. МОБИЛЬНОЕ БУРГЕР-МЕНЮ
// ==========================================

const menuButton = document.querySelector(".menu-toggle");
const nav = document.querySelector(".main-nav");

// Открытие и закрытие меню
menuButton.addEventListener("click", () => {
    const isOpen = nav.classList.toggle("is-open");

    menuButton.setAttribute(
        "aria-expanded",
        String(isOpen)
    );

    menuButton.setAttribute(
        "aria-label",
        isOpen ? "Закрыть меню" : "Открыть меню"
    );
});

// Закрываем меню после перехода к разделу
nav.querySelectorAll("a").forEach(link => {
    link.addEventListener("click", () => {
        nav.classList.remove("is-open");
        menuButton.setAttribute("aria-expanded", "false");
    });
});


// ==========================================
// 3. ФИЛЬТРАЦИЯ НАВЫКОВ
// ==========================================

const filterButtons = document.querySelectorAll(".filter-btn");
const skillCards = document.querySelectorAll(".skill-card");

filterButtons.forEach(button => {

    button.addEventListener("click", () => {

        // Убираем активное состояние у всех кнопок
        filterButtons.forEach(item => {
            item.classList.remove("is-active");
        });

        // Выделяем выбранную кнопку
        button.classList.add("is-active");

        const category = button.dataset.filter;

        // Показываем только нужные карточки
        skillCards.forEach(card => {

            if (
                category === "all" ||
                card.dataset.category === category
            ) {
                card.classList.remove("is-hidden");
            } else {
                card.classList.add("is-hidden");
            }

        });

    });

});


// ==========================================
// 4. СЛАЙДЕРЫ ФОТОГРАФИЙ ПРОЕКТОВ
// ==========================================

document.querySelectorAll("[data-slider]").forEach(slider => {

    const track = slider.querySelector(".slides");
    const slides = [...slider.querySelectorAll(".slide")];
    const dots = [...slider.querySelectorAll(".dot")];

    let current = 0;

    // Функция переключения слайдов
    function showSlide(index) {

        current = (index + slides.length) % slides.length;

        track.style.transform = `translateX(-${current * 100}%)`;

        // Обновляем активную точку
        dots.forEach((dot, i) => {
            dot.classList.toggle("is-active", i === current);
        });

    }

    // Предыдущий слайд
    slider.querySelector(".prev").addEventListener("click", () => {
        showSlide(current - 1);
    });

    // Следующий слайд
    slider.querySelector(".next").addEventListener("click", () => {
        showSlide(current + 1);
    });

    // Переключение через точки
    dots.forEach((dot, index) => {
        dot.addEventListener("click", () => {
            showSlide(index);
        });
    });

});


// ==========================================
// 5. ПРОВЕРКА ФОРМЫ ОБРАТНОЙ СВЯЗИ
// ==========================================

const form = document.querySelector("#contact-form");
const formMessage = document.querySelector(".form-message");

form.addEventListener("submit", event => {

    // Запрещаем стандартную отправку формы
    event.preventDefault();

    // Получаем значения полей
    const name = form.elements.name.value.trim();
    const email = form.elements.email.value.trim();
    const message = form.elements.message.value.trim();

    // Проверяем формат электронной почты
    const emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

    // Проверка имени
    if (name.length < 2) {

        showFormMessage(
            "Пожалуйста, введите имя (не менее 2 символов).",
            false
        );

        form.elements.name.focus();
        return;
    }

    // Проверка электронной почты
    if (!emailPattern.test(email)) {

        showFormMessage(
            "Проверьте правильность электронной почты.",
            false
        );

        form.elements.email.focus();
        return;
    }

    // Проверка сообщения
    if (message.length < 10) {

        showFormMessage(
            "Сообщение должно содержать не менее 10 символов.",
            false
        );

        form.elements.message.focus();
        return;
    }

    // Успешная проверка
    showFormMessage(
        `Спасибо, ${name}! Форма заполнена корректно. Это демонстрация — сообщение не отправлено.`,
        true
    );

    // Очищаем поля
    form.reset();

});


// ==========================================
// 6. ВЫВОД СООБЩЕНИЙ ФОРМЫ
// ==========================================

function showFormMessage(message, success) {

    formMessage.textContent = message;

    if (success) {
        formMessage.className = "form-message success";
    } else {
        formMessage.className = "form-message error";
    }

}
