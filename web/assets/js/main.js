/* =========================================================
   LUXE DRIVE – main.js
   Các hiệu ứng giao diện dùng chung (không phụ thuộc backend)
   ========================================================= */
(function () {
    'use strict';

    /* ---------- Navbar đổi nền khi cuộn ---------- */
    const nav = document.querySelector('.lx-nav');
    const toTop = document.querySelector('.lx-to-top');
    const onScroll = () => {
        const y = window.scrollY;
        if (nav && !nav.classList.contains('is-solid')) {
            nav.classList.toggle('is-scrolled', y > 40);
        }
        if (toTop) toTop.classList.toggle('is-visible', y > 600);
    };
    window.addEventListener('scroll', onScroll, { passive: true });
    onScroll();

    if (toTop) {
        toTop.addEventListener('click', (e) => {
            e.preventDefault();
            window.scrollTo({ top: 0, behavior: 'smooth' });
        });
    }

    /* ---------- Reveal khi cuộn tới ---------- */
    const reveals = document.querySelectorAll('.reveal');
    if ('IntersectionObserver' in window) {
        const io = new IntersectionObserver((entries) => {
            entries.forEach((entry) => {
                if (entry.isIntersecting) {
                    entry.target.classList.add('is-visible');
                    io.unobserve(entry.target);
                }
            });
        }, { threshold: 0.15, rootMargin: '0px 0px -40px 0px' });
        reveals.forEach((el) => io.observe(el));
    } else {
        reveals.forEach((el) => el.classList.add('is-visible'));
    }

    /* ---------- Đếm số (stats) ---------- */
    const counters = document.querySelectorAll('[data-count]');
    const runCounter = (el) => {
        const target = parseFloat(el.dataset.count);
        const suffix = el.dataset.suffix || '';
        const duration = 1800;
        const start = performance.now();
        const step = (now) => {
            const p = Math.min((now - start) / duration, 1);
            const eased = 1 - Math.pow(1 - p, 3);
            el.textContent = Math.floor(target * eased).toLocaleString('vi-VN') + suffix;
            if (p < 1) requestAnimationFrame(step);
        };
        requestAnimationFrame(step);
    };
    if (counters.length && 'IntersectionObserver' in window) {
        const co = new IntersectionObserver((entries) => {
            entries.forEach((entry) => {
                if (entry.isIntersecting) {
                    runCounter(entry.target);
                    co.unobserve(entry.target);
                }
            });
        }, { threshold: 0.6 });
        counters.forEach((el) => co.observe(el));
    }

    /* ---------- Ngày nhận/trả: không cho chọn ngày quá khứ ---------- */
    const today = new Date().toISOString().split('T')[0];
    document.querySelectorAll('input[type="date"]').forEach((input) => {
        if (!input.min) input.min = today;
    });
    document.querySelectorAll('[data-date-start]').forEach((startInput) => {
        const endInput = document.getElementById(startInput.dataset.dateStart);
        if (!endInput) return;
        startInput.addEventListener('change', () => {
            endInput.min = startInput.value;
            if (endInput.value && endInput.value < startInput.value) endInput.value = startInput.value;
        });
    });

    /* ---------- Yêu thích (toggle icon) ---------- */
    document.querySelectorAll('.lx-car-fav').forEach((btn) => {
        btn.addEventListener('click', (e) => {
            e.preventDefault();
            btn.classList.toggle('is-active');
            const icon = btn.querySelector('i');
            if (icon) {
                icon.classList.toggle('bi-heart');
                icon.classList.toggle('bi-heart-fill');
            }
        });
    });

    /* ---------- Chip lọc ---------- */
    document.querySelectorAll('.lx-chip-group[data-single]').forEach((group) => {
        group.addEventListener('click', (e) => {
            const chip = e.target.closest('.lx-chip');
            if (!chip) return;
            group.querySelectorAll('.lx-chip').forEach((c) => c.classList.remove('is-active'));
            chip.classList.add('is-active');
        });
    });
    document.querySelectorAll('.lx-chip-group:not([data-single]) .lx-chip').forEach((chip) => {
        chip.addEventListener('click', () => chip.classList.toggle('is-active'));
    });

    /* ---------- Range giá ---------- */
    document.querySelectorAll('[data-range-output]').forEach((range) => {
        const out = document.getElementById(range.dataset.rangeOutput);
        const update = () => {
            if (out) out.textContent = Number(range.value).toLocaleString('vi-VN') + ' ₫';
        };
        range.addEventListener('input', update);
        update();
    });

    /* ---------- Gallery chi tiết xe ---------- */
    const mainImg = document.getElementById('galleryMain');
    document.querySelectorAll('.lx-thumb:not([data-scale])').forEach((thumb) => {
        thumb.addEventListener('click', () => {
            if (!mainImg) return;
            document.querySelectorAll('.lx-thumb').forEach((t) => t.classList.remove('is-active'));
            thumb.classList.add('is-active');
            mainImg.style.opacity = 0;
            setTimeout(() => {
                mainImg.src = thumb.dataset.src;
                mainImg.style.opacity = 1;
            }, 200);
        });
    });

    /* ---------- Hiện / ẩn mật khẩu ---------- */
    document.querySelectorAll('.lx-eye').forEach((btn) => {
        btn.addEventListener('click', () => {
            const input = btn.parentElement.querySelector('input');
            const icon = btn.querySelector('i');
            const show = input.type === 'password';
            input.type = show ? 'text' : 'password';
            icon.classList.toggle('bi-eye', !show);
            icon.classList.toggle('bi-eye-slash', show);
        });
    });

    /* ---------- Tính tiền thuê (car-detail + booking) ----------
       Chỉ là demo phía client; giá chính thức sẽ do
       PriceCalculator (util) tính lại ở Servlet.             */
    const fmt = (n) => n.toLocaleString('vi-VN') + ' ₫';
    document.querySelectorAll('[data-price-calc]').forEach((form) => {
        const pricePerDay = Number(form.dataset.priceCalc);
        const start = form.querySelector('[name="startDate"]');
        const end = form.querySelector('[name="endDate"]');
        const extras = form.querySelectorAll('[data-extra]');
        const out = {
            days: form.querySelector('[data-out="days"]'),
            rent: form.querySelector('[data-out="rent"]'),
            extra: form.querySelector('[data-out="extra"]'),
            vat: form.querySelector('[data-out="vat"]'),
            total: form.querySelector('[data-out="total"]'),
            deposit: form.querySelector('[data-out="deposit"]')
        };
        const calc = () => {
            let days = 1;
            if (start && end && start.value && end.value) {
                const diff = (new Date(end.value) - new Date(start.value)) / 86400000;
                days = Math.max(1, Math.ceil(diff));
            }
            const rent = pricePerDay * days;
            let extra = 0;
            extras.forEach((x) => {
                if (x.checked) extra += Number(x.dataset.extra) * (x.dataset.perDay !== undefined ? days : 1);
            });
            const total = rent + extra;
            if (out.days) out.days.textContent = days + ' ngày';
            if (out.rent) out.rent.textContent = fmt(rent);
            if (out.extra) out.extra.textContent = fmt(extra);
            if (out.vat) out.vat.textContent = 'Đã bao gồm';
            if (out.total) out.total.textContent = fmt(total);
            if (out.deposit) out.deposit.textContent = fmt(Math.round(total * 0.3));
        };
        [start, end, ...extras].forEach((el) => el && el.addEventListener('change', calc));
        calc();
    });
})();
