/* Main Javascript for Escape Room Template */

// RTL Initial Load
const savedRtl = localStorage.getItem('rtlMode');
if (savedRtl === 'true') {
    document.dir = 'rtl';
}

window.toggleRTL = function() {
    if (document.dir === 'rtl') {
        document.dir = 'ltr';
        localStorage.setItem('rtlMode', 'false');
    } else {
        document.dir = 'rtl';
        localStorage.setItem('rtlMode', 'true');
    }
};

document.addEventListener("DOMContentLoaded", () => {
    
    // Theme Toggle Logic
    const themeToggleBtns = document.querySelectorAll('.theme-toggle-btn, #theme-toggle');
    const htmlElement = document.documentElement;
    
    // Check local storage for theme
    const savedTheme = localStorage.getItem('theme') || 'dark'; // Default to dark for Escape Room
    htmlElement.setAttribute('data-theme', savedTheme);
    updateToggleIcons(savedTheme);

    themeToggleBtns.forEach(btn => {
        btn.addEventListener('click', () => {
            let currentTheme = htmlElement.getAttribute('data-theme');
            let newTheme = currentTheme === 'dark' ? 'light' : 'dark';
            htmlElement.setAttribute('data-theme', newTheme);
            localStorage.setItem('theme', newTheme);
            updateToggleIcons(newTheme);
        });
    });

    function updateToggleIcons(theme) {
        themeToggleBtns.forEach(btn => {
            const icon = btn.querySelector('i');
            if (icon) {
                if (theme === 'dark') {
                    icon.classList.remove('bi-moon');
                    icon.classList.add('bi-sun');
                } else {
                    icon.classList.remove('bi-sun');
                    icon.classList.add('bi-moon');
                }
            }
        });
    }

    // Navbar Active State Logic
    const currentPath = window.location.pathname.split("/").pop().split("?")[0].split("#")[0];
    const navLinks = document.querySelectorAll('.navbar-nav .nav-link');
    navLinks.forEach(link => {
        const linkPath = link.getAttribute('href');
        if (!linkPath) return;

        // Check exact match, root fallback, or detail page mappings
        const isExactMatch = linkPath === currentPath;
        const isRootFallback = (currentPath === '' || currentPath === 'index.html') && linkPath === 'index.html';
        const isServiceDetailMatch = currentPath.startsWith('service-details') && linkPath === 'services.html';
        const isBlogDetailMatch = currentPath.startsWith('blog-details') && linkPath === 'blog.html';

        if (isExactMatch || isRootFallback || isServiceDetailMatch || isBlogDetailMatch) {
            link.classList.add('active');
            link.setAttribute('aria-current', 'page');
        } else {
            link.classList.remove('active');
            link.removeAttribute('aria-current');
        }
    });


    // Back to Top Button Logic
    const backToTopBtn = document.getElementById('backToTop');
    if (backToTopBtn) {
        window.addEventListener('scroll', () => {
            if (window.scrollY > 300) {
                backToTopBtn.style.display = 'block';
            } else {
                backToTopBtn.style.display = 'none';
            }
        });

        backToTopBtn.addEventListener('click', () => {
            window.scrollTo({ top: 0, behavior: 'smooth' });
        });
    }
});
