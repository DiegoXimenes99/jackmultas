Config = {}

-- Debug mode (printa erros e informações no console)
Config.Debug = true

-- Job permitido para aplicar multas
Config.PoliceJob = 'police'

-- Integração com PS-Banking
Config.UseBanking = true -- Se true, em vez de cobrar na hora, gera uma fatura no banco
Config.BankingDeadline = 3 -- Prazo em dias para pagar a multa antes de dobrar e cobrar
Config.DoubleOnExpire = true -- Se true, o valor dobra e é cobrado automaticamente
Config.MaxTotalFine = 100000 -- Limite máximo de segurança para uma única aplicação de multas (evita abusos)
Config.CheckInterval = 3600000 -- Intervalo de verificação de multas vencidas (ms) - Padrão: 1 hora

-- Configurações do Discord Embed
Config.DiscordConfig = {
    title = '🚔 Nova Multa Aplicada',
    color = 15158332, -- Vermelho
    footer = 'Sistema de Multas',
    thumbnail = 'https://i.imgur.com/wJKXq6L.png' -- Ícone de polícia
}

-- Configurações visuais da multa (NUI)
Config.FineDisplay = {
    showDuration = 8000, -- Tempo que a multa fica na tela (ms)
    
    -- Posição do texto do valor na imagem
    valueText = {
        top = '58%', -- Distância do topo (ajuste conforme necessário)
        left = '50%', -- Centralizado horizontalmente
        fontSize = '42px', -- Tamanho da fonte
        fontWeight = 'bold',
        color = 'FF050505', -- Cor preta
        textShadow = '2px 2px 4px rgba(255,255,255,0.3)', -- Sombra branca suave
        fontFamily = 'Arial, sans-serif'
    }
}

-- Tabela de Multas (Código de Trânsito)
Config.Fines = {
    { label = "Excesso de Velocidade (Leve)", value = 500, category = "Velocidade" },
    { label = "Excesso de Velocidade (Grave)", value = 1500, category = "Velocidade" },
    { label = "Avançar Sinal Vermelho", value = 800, category = "Sinalização" },
    { label = "Estacionamento Proibido", value = 300, category = "Estacionamento" },
    { label = "Direção Perigosa", value = 2500, category = "Direção" },
    { label = "Veículo Sem Placa", value = 5000, category = "Documentação" },
    { label = "Uso de Celular ao Volante", value = 1200, category = "Atenção" },
    { label = "Condução Sob Efeito de Álcool", value = 10000, category = "Grave" },
    { label = "Fuga de Abordagem", value = 15000, category = "Grave" },
    { label = "Veículo Danificado", value = 700, category = "Conservação" },
}

-- Mensagens
Config.Locale = {
    no_permission = 'Você não tem permissão para aplicar multas!',
    no_player_nearby = 'Nenhum jogador próximo!',
    invalid_amount = 'Nenhuma infração selecionada!',
    insufficient_funds = 'O jogador não tem dinheiro suficiente no banco!',
    fine_applied = 'Multa enviada para o Banco! Valor total: R$%s',
    fine_received = 'Você recebeu multas pendentes no Banco! Total: R$%s',
    fine_doubled = 'Sua multa de R$%s venceu e o valor dobrou para R$%s!',
    enter_amount = 'Selecione as infrações:',
    cancel = 'Aplicação de multa cancelada.',
}

-- Função de debug (printa apenas se Config.Debug = true)
function DebugPrint(...)
    if Config.Debug then
        print('[MULTAS-DEBUG]', ...)
    end
end