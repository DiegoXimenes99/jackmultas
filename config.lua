Config = {}

-- Debug mode (printa erros e informações no console)
Config.Debug = true

-- Job permitido para aplicar multas
Config.PoliceJob = 'police'

-- Webhook do Discord para logs
Config.Webhook = 'https://discord.com/api/webhooks/1463330778913177766/Guf5Bouq6nhWfCEMdkQ3HHpgzouaJqFFVPA7hLYj-EVSAI9HiCU_MEPct7IScaG3_q3c'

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

-- Mensagens
Config.Locale = {
    no_permission = 'Você não tem permissão para aplicar multas!',
    no_player_nearby = 'Nenhum jogador próximo!',
    invalid_amount = 'Valor inválido! Digite apenas números.',
    insufficient_funds = 'O jogador não tem dinheiro suficiente no banco!',
    fine_applied = 'Multa de R$%s aplicada com sucesso!',
    fine_received = 'Você recebeu uma multa de R$%s!',
    enter_amount = 'Digite o valor da multa (R$):',
    cancel = 'Aplicação de multa cancelada.',
}

-- Função de debug (printa apenas se Config.Debug = true)
function DebugPrint(...)
    if Config.Debug then
        print('[MULTAS-DEBUG]', ...)
    end
end