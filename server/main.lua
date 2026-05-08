local QBCore = exports['qb-core']:GetCoreObject()

-- Função para enviar log ao Discord
local function SendDiscordLog(officer, target, amount, reason)
    -- Verifica se o webhook está configurado
    if not Config.Webhook or Config.Webhook == '' then
        DebugPrint('Error: Webhook URL not configured')
        return
    end
    
    local officerData = QBCore.Functions.GetPlayer(officer)
    local targetData = QBCore.Functions.GetPlayer(target)
    
    if not officerData or not targetData then
        DebugPrint('Error: Could not get player data for Discord log')
        return
    end
    
    -- Dados seguros para evitar erros
    local officerName = (officerData.PlayerData.charinfo.firstname or 'N/A') .. ' ' .. (officerData.PlayerData.charinfo.lastname or 'N/A')
    local targetName = (targetData.PlayerData.charinfo.firstname or 'N/A') .. ' ' .. (targetData.PlayerData.charinfo.lastname or 'N/A')
    local officerSteam = officerData.PlayerData.steam or officerData.PlayerData.license or 'N/A'
    local targetSteam = targetData.PlayerData.steam or targetData.PlayerData.license or 'N/A'
    
    local embed = {
        {
            title = Config.DiscordConfig.title,
            color = Config.DiscordConfig.color,
            thumbnail = {
                url = Config.DiscordConfig.thumbnail
            },
            fields = {
                {
                    name = '👮 Policial',
                    value = string.format('**Nome:** %s\n**ID:** %s\n**Steam:** %s',
                        officerName,
                        officer,
                        officerSteam
                    ),
                    inline = true
                },
                {
                    name = '👤 Multado',
                    value = string.format('**Nome:** %s\n**ID:** %s\n**Steam:** %s',
                        targetName,
                        target,
                        targetSteam
                    ),
                    inline = true
                },
                {
                    name = '💰 Valor da Multa',
                    value = 'R$ ' .. QBCore.Shared.CommaValue(amount),
                    inline = false
                },
                {
                    name = '📝 Motivo',
                    value = reason or 'Não especificado',
                    inline = false
                }
            },
            footer = {
                text = Config.DiscordConfig.footer .. ' | ' .. os.date('%d/%m/%Y às %H:%M:%S')
            },
            timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ')
        }
    }
    
    local payload = {
        username = 'Sistema de Multas',
        avatar_url = 'https://i.imgur.com/wJKXq6L.png',
        embeds = embed
    }
    
    DebugPrint('Sending Discord webhook...')
    DebugPrint('Webhook URL:', Config.Webhook)
    DebugPrint('Payload:', json.encode(payload))
    
    PerformHttpRequest(Config.Webhook, function(err, text, headers)
        DebugPrint('Webhook response - Status:', err, 'Text:', text)
        if err == 200 or err == 204 then
            DebugPrint('Discord log sent successfully!')
        else
            DebugPrint('Discord webhook error - Status:', err)
            DebugPrint('Response text:', text)
            DebugPrint('Response headers:', json.encode(headers or {}))
        end
    end, 'POST', json.encode(payload), {
        ['Content-Type'] = 'application/json',
        ['User-Agent'] = 'FiveM-Webhook'
    })
end

-- Evento para aplicar multa
RegisterNetEvent('police:server:applyFine', function(targetId, infractionIndexes, observation)
    local src = source
    local officer = QBCore.Functions.GetPlayer(src)
    local target = QBCore.Functions.GetPlayer(targetId)
    
    -- Validações básicas
    if not officer or not target then return end
    
    if officer.PlayerData.job.name ~= Config.PoliceJob then
        TriggerClientEvent('QBCore:Notify', src, Config.Locale.no_permission, 'error')
        return
    end

    -- Verificação de Distância
    local officerPed = GetPlayerPed(src)
    local targetPed = GetPlayerPed(targetId)
    local dist = #(GetEntityCoords(officerPed) - GetEntityCoords(targetPed))
    
    if dist > 15.0 then
        TriggerClientEvent('QBCore:Notify', src, "O jogador está muito longe!", 'error')
        return
    end
    
    -- Cálculo do valor no Servidor (SEGURANÇA contra exploits)
    local totalAmount = 0
    local reasons = {}
    
    if type(infractionIndexes) ~= 'table' then return end
    
    for _, index in ipairs(infractionIndexes) do
        local fine = Config.Fines[index]
        if fine then
            totalAmount = totalAmount + fine.value
            table.insert(reasons, fine.label)
        end
    end
    
    local finalReason = table.concat(reasons, ", ")
    if observation and observation ~= "" then
        finalReason = finalReason .. " | Obs: " .. observation
    end

    -- Limite de segurança
    if totalAmount > Config.MaxTotalFine then
        totalAmount = Config.MaxTotalFine
        DebugPrint('Warning: Fine capped at MaxTotalFine for source:', src)
    end
    
    if totalAmount <= 0 then
        TriggerClientEvent('QBCore:Notify', src, Config.Locale.invalid_amount, 'error')
        return
    end
    
    if Config.UseBanking then
        -- Integração com PS-Banking
        exports["ps-banking"]:createBill({
            identifier = target.PlayerData.citizenid,
            identifier2 = officer.PlayerData.citizenid,
            description = "Multa: " .. finalReason,
            type = "Fine",
            amount = totalAmount
        })
        
        TriggerClientEvent('QBCore:Notify', src, Config.Locale.fine_applied:format(QBCore.Shared.CommaValue(totalAmount)), 'success')
        TriggerClientEvent('police:client:receiveFine', targetId, totalAmount)
        SendDiscordLog(src, targetId, totalAmount, finalReason)
    else
        -- Cobrança direta
        local removed = target.Functions.RemoveMoney('bank', totalAmount, 'police-fine')
        if removed then
            TriggerClientEvent('QBCore:Notify', src, Config.Locale.fine_applied:format(QBCore.Shared.CommaValue(totalAmount)), 'success')
            TriggerClientEvent('police:client:receiveFine', targetId, totalAmount)
            SendDiscordLog(src, targetId, totalAmount, finalReason)
        else
            TriggerClientEvent('QBCore:Notify', src, 'Erro ao processar o pagamento!', 'error')
        end
    end
end)

-- Sistema de Multas Vencidas com Cobrança Automática (Mesmo Negativo)
if Config.DoubleOnExpire then
    CreateThread(function()
        while true do
            Wait(Config.CheckInterval)
            DebugPrint('Checking for expired fines and applying auto-deduction...')
            
            -- Busca multas não pagas que passaram do prazo
            local result = MySQL.query.await([[
                SELECT id, identifier, amount, description 
                FROM ps_banking_bills 
                WHERE type = 'Fine' 
                AND isPaid = 0 
                AND date < NOW() - INTERVAL ? DAY
            ]], { Config.BankingDeadline })
            
            if result and #result > 0 then
                for _, bill in ipairs(result) do
                    local oldAmount = bill.amount
                    local finalAmount = oldAmount * 2 -- Dobra o valor por atraso
                    
                    DebugPrint('Applying auto-deduction for expired fine. ID:', bill.id, 'CitizenID:', bill.identifier, 'Amount:', finalAmount)
                    
                    -- 1. Tenta encontrar a conta bancária no ps-banking
                    -- O ps-banking guarda o identifier (citizenid) dentro de um JSON na coluna 'owner'
                    local account = MySQL.query.await([[
                        SELECT id, balance FROM ps_banking_accounts 
                        WHERE holder = ? OR owner LIKE ?
                    ]], { bill.identifier, '%' .. bill.identifier .. '%' })

                    if account and account[1] then
                        -- 2. Retira o dinheiro (mesmo que fique negativo)
                        MySQL.update.await([[
                            UPDATE ps_banking_accounts 
                            SET balance = balance - ? 
                            WHERE id = ?
                        ]], { finalAmount, account[1].id })

                        -- 3. Registra a transação no histórico do ps-banking
                        MySQL.insert.await([[
                            INSERT INTO ps_banking_transactions (identifier, description, type, amount, date, isIncome) 
                            VALUES (?, ?, ?, ?, NOW(), ?)
                        ]], { bill.identifier, "Cobrança Automática: " .. bill.description .. " (Dobrada por atraso)", "bank", finalAmount, false })

                        -- 4. Deleta a fatura pois já foi cobrada
                        MySQL.query.await("DELETE FROM ps_banking_bills WHERE id = ?", { bill.id })

                        -- 5. Notifica o jogador se ele estiver online
                        local player = QBCore.Functions.GetPlayerByCitizenId(bill.identifier)
                        if player then
                            TriggerClientEvent('QBCore:Notify', player.PlayerData.source, 
                                "Sua multa de R$"..QBCore.Shared.CommaValue(oldAmount).." venceu e foi cobrada automaticamente (dobrada) do seu banco!", 
                                'error', 10000)
                        end
                        DebugPrint('Auto-deduction success for:', bill.identifier)
                    else
                        DebugPrint('Error: Could not find bank account for auto-deduction:', bill.identifier)
                    end
                end
            end
        end
    end)
end

DebugPrint('Server script loaded successfully')