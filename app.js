(function () {
  'use strict';

  const form = document.getElementById('requestForm');
  const errEl = document.getElementById('err');

  if (!form) return;

  // Утилита: показать ошибку
  function showError(msg) {
    errEl.textContent = msg;
    errEl.style.color = '#ff5252';
  }

  // Утилита: показать успех
  function showSuccess(msg) {
    errEl.textContent = msg;
    errEl.style.color = '#2ee6a8';
  }

  // Валидация телефона
  function isValidPhone(phone) {
    return /^\+?[0-9]{10,15}$/.test(phone.replace(/[\s\-()]/g, ''));
  }

  form.addEventListener('submit', async function (e) {
    e.preventDefault();
    errEl.textContent = '';

    // 1. Honeypot — если заполнен, это бот
    const hp = form.querySelector('[name="hp"]');
    if (hp && hp.value.trim() !== '') {
      // Молча отправляем, но не показываем успех
      return;
    }

    // 2. Клиентская валидация
    const serviceId = form.service_id.value;
    const name = form.name.value.trim();
    const phone = form.phone.value.trim();

    if (!serviceId) { showError('Выберите услугу из списка'); return; }
    if (name.length < 2 || name.length > 120) { showError('Имя должно быть от 2 до 120 символов'); return; }
    if (!isValidPhone(phone)) { showError('Введите корректный телефон (10–15 цифр)'); return; }

    // 3. Отправка через fetch
    const data = new FormData(form);
    try {
      const response = await fetch('/api/submit.php', {
        method: 'POST',
        body: data,
      });

      const json = await response.json();

      if (json.ok) {
        form.reset();
        showSuccess('Заявка принята! ID: ' + json.request_id + '. Перезвоним в течение 15 минут.');
      } else {
        showError('Ошибка: ' + (json.error || 'проверьте поля'));
      }
    } catch (err) {
      showError('Сервер недоступен. Позвоните: +7 (3452) 38-10-48');
      console.error(err);
    }
  });

  // Маска телефона (простая)
  const phoneInput = form.querySelector('[name="phone"]');
  if (phoneInput) {
    phoneInput.addEventListener('input', function () {
      let v = this.value.replace(/[^\d+]/g, '');
      if (v.length > 0 && v[0] !== '+') v = '+' + v;
      this.value = v;
    });
  }
})();