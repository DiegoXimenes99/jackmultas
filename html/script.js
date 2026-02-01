// Formata número para moeda brasileira
function formatCurrency(value) {
    return new Intl.NumberFormat('pt-BR', {
        style: 'currency',
        currency: 'BRL'
    }).format(value);
}

// Recebe mensagens do cliente
window.addEventListener('message', function(event) {
    const data = event.data;
    
    if (data.action === 'showFine') {
        showFineTicket(data.amount);
    }
});

// Mostra o ticket de multa
function showFineTicket(amount) {
    const container = document.getElementById('fineContainer');
    const valueElement = document.getElementById('fineValue');
    
    // Atualiza o valor
    valueElement.textContent = formatCurrency(amount);
    
    // Mostra o container
    container.classList.remove('hidden');
    
    // Som de notificação (opcional)
    playSound();
    
    // Esconde após o tempo configurado (8 segundos padrão)
    setTimeout(() => {
        container.classList.add('hidden');
    }, 8000);
}

// Toca som de notificação
function playSound() {
    // Você pode adicionar um som aqui se desejar
    // const audio = new Audio('path/to/sound.mp3');
    // audio.volume = 0.3;
    // audio.play();
}

// Debug
console.log('[MULTAS] NUI Script loaded successfully');