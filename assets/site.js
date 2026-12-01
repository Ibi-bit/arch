(() => {
    const links = [...document.querySelectorAll(".ws a")];
    const items = links
        .map((link) => ({ link, target: document.querySelector(link.hash) }))
        .filter((item) => item.target);

    const setActive = (id) => {
        for (const { link } of items) {
            const active = link.hash === `#${id}`;
            link.classList.toggle("active", active);
            if (active) {
                link.setAttribute("aria-current", "location");
            } else {
                link.removeAttribute("aria-current");
            }
        }
    };

    const update = () => {
        let current = items[0].link.hash.slice(1);
        for (const { link, target } of items) {
            if (target.getBoundingClientRect().top <= 64) {
                current = link.hash.slice(1);
            }
        }
        setActive(current);
    };

    let ticking = false;
    addEventListener("scroll", () => {
        if (ticking) return;
        ticking = true;
        requestAnimationFrame(() => {
            ticking = false;
            update();
        });
    }, { passive: true });

    addEventListener("resize", update);
    update();
})();
