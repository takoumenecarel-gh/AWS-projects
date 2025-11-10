// Resume Interactive Features
document.addEventListener('DOMContentLoaded', function() {
    // Add smooth scrolling for anchor links
    document.querySelectorAll('a[href^="#"]').forEach(anchor => {
        anchor.addEventListener('click', function (e) {
            e.preventDefault();
            const target = document.querySelector(this.getAttribute('href'));
            if (target) {
                target.scrollIntoView({
                    behavior: 'smooth',
                    block: 'start'
                });
            }
        });
    });

    // Add animation to skill tags on load
    const skillTags = document.querySelectorAll('.skill, .tech');
    const observerOptions = {
        threshold: 0.1,
        rootMargin: '0px 0px -50px 0px'
    };

    const observer = new IntersectionObserver((entries) => {
        entries.forEach(entry => {
            if (entry.isIntersecting) {
                entry.target.style.opacity = '0';
                entry.target.style.transform = 'translateY(20px)';
                entry.target.style.transition = 'opacity 0.6s ease, transform 0.6s ease';
                
                setTimeout(() => {
                    entry.target.style.opacity = '1';
                    entry.target.style.transform = 'translateY(0)';
                }, Math.random() * 200);
                
                observer.unobserve(entry.target);
            }
        });
    }, observerOptions);

    skillTags.forEach(tag => {
        observer.observe(tag);
    });

    // Add hover effect to sections
    const sections = document.querySelectorAll('.section');
    sections.forEach(section => {
        section.addEventListener('mouseenter', function() {
            this.style.transform = 'translateX(5px)';
            this.style.transition = 'transform 0.3s ease';
        });
        
        section.addEventListener('mouseleave', function() {
            this.style.transform = 'translateX(0)';
        });
    });

    // Add click animation to contact items
    const contactItems = document.querySelectorAll('.contact-item');
    contactItems.forEach(item => {
        item.addEventListener('click', function() {
            // Copy email or phone to clipboard if available
            const text = this.querySelector('span:last-child').textContent;
            if (text.includes('@') || text.includes('+')) {
                navigator.clipboard.writeText(text).then(() => {
                    // Show temporary feedback
                    const originalContent = this.innerHTML;
                    this.innerHTML = '<span>📋</span><span>Copied!</span>';
                    this.style.backgroundColor = 'rgba(255, 255, 255, 0.2)';
                    this.style.borderRadius = '5px';
                    this.style.padding = '5px';
                    
                    setTimeout(() => {
                        this.innerHTML = originalContent;
                        this.style.backgroundColor = 'transparent';
                        this.style.padding = '0';
                    }, 1500);
                }).catch(() => {
                    console.log('Clipboard not available');
                });
            }
        });
        
        // Add cursor pointer for clickable items
        const text = item.querySelector('span:last-child').textContent;
        if (text.includes('@') || text.includes('+')) {
            item.style.cursor = 'pointer';
            item.title = 'Click to copy';
        }
    });

    // Add print button functionality
    const printButton = document.createElement('button');
    printButton.innerHTML = '🖨️ Print Resume';
    printButton.style.cssText = `
        position: fixed;
        bottom: 20px;
        right: 20px;
        background: #667eea;
        color: white;
        border: none;
        padding: 12px 20px;
        border-radius: 25px;
        cursor: pointer;
        font-weight: 500;
        box-shadow: 0 4px 15px rgba(102, 126, 234, 0.3);
        transition: all 0.3s ease;
        z-index: 1000;
    `;
    
    printButton.addEventListener('mouseenter', function() {
        this.style.transform = 'translateY(-2px)';
        this.style.boxShadow = '0 6px 20px rgba(102, 126, 234, 0.4)';
    });
    
    printButton.addEventListener('mouseleave', function() {
        this.style.transform = 'translateY(0)';
        this.style.boxShadow = '0 4px 15px rgba(102, 126, 234, 0.3)';
    });
    
    printButton.addEventListener('click', function() {
        window.print();
    });
    
    document.body.appendChild(printButton);

    // Add loading animation completion
    document.body.style.opacity = '0';
    document.body.style.transition = 'opacity 0.5s ease';
    setTimeout(() => {
        document.body.style.opacity = '1';
    }, 100);

    console.log('Resume loaded successfully! 🎉');
    console.log('Features: Smooth scrolling, animations, print button, clipboard copy');
});