/* ═══════════════════════════════════════════════
   LuxStay — Main JavaScript
   ═══════════════════════════════════════════════ */

// ── Mobile Nav Toggle ──
document.addEventListener('DOMContentLoaded', () => {
    const toggle = document.getElementById('navToggle');
    const links = document.getElementById('navLinks');

    if (toggle && links) {
        toggle.addEventListener('click', () => {
            links.classList.toggle('nav__links--open');
            toggle.classList.toggle('nav__toggle--active');
        });
    }

    // ── Navbar scroll effect ──
    const nav = document.getElementById('mainNav');
    if (nav) {
        window.addEventListener('scroll', () => {
            if (window.scrollY > 40) {
                nav.style.background = 'rgba(14,14,14,.97)';
                nav.style.borderBottomColor = 'rgba(201,168,76,.2)';
            } else {
                nav.style.background = 'rgba(14,14,14,.92)';
                nav.style.borderBottomColor = 'rgba(201,168,76,.12)';
            }
        });
    }

    // ── Fade-up animation on scroll ──
    const fadeEls = document.querySelectorAll('.fade-up');
    if (fadeEls.length && 'IntersectionObserver' in window) {
        const obs = new IntersectionObserver((entries) => {
            entries.forEach(e => {
                if (e.isIntersecting) {
                    e.target.style.animationPlayState = 'running';
                    obs.unobserve(e.target);
                }
            });
        }, { threshold: 0.1 });
        fadeEls.forEach(el => {
            el.style.animationPlayState = 'paused';
            obs.observe(el);
        });
    }

    // ── Auto-dismiss flash messages ──
    const flashes = document.querySelectorAll('.flash');
    flashes.forEach(f => {
        setTimeout(() => {
            f.style.opacity = '0';
            f.style.transform = 'translateX(20px)';
            setTimeout(() => f.remove(), 300);
        }, 5000);
    });
});
