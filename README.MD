# 🚓 Police Fine System (QBCore + ox_target)

Script simples e funcional para **aplicação de multas entre jogadores** usando **QBCore**, **ox_target** e **qb-input**.  
A interação é feita diretamente ao mirar em outro player, garantindo praticidade e imersão para policiais.

---

## 📌 Funcionalidades

- ✅ Aplicar multa em jogadores próximos
- ✅ Restrição por **job** (ex: polícia)
- ✅ Menu de input para valor e motivo da multa
- ✅ Validação de valor inválido
- ✅ Notificação para quem aplica e para quem recebe
- ✅ Exibição de NUI com o valor da multa
- ✅ Integração com `ox_target`
- ✅ Totalmente client-side (evento server separado)

---

## 🧠 Como funciona

1. O script detecta quando o jogador entra no servidor ou troca de emprego.
2. Se o jogador tiver o **job configurado como policial**, ele poderá:
   - Mirar em outro player
   - Selecionar **“Aplicar Multa”**
3. Um menu (`qb-input`) será aberto solicitando:
   - 💰 Valor da multa
   - 📝 Motivo (opcional)
4. A multa é enviada ao servidor via evento.
5. O jogador multado recebe:
   - Notificação
   - Interface NUI com o valor da multa

---

## 📦 Dependências

Certifique-se de ter os recursos abaixo instalados e funcionando:

- [`qb-core`](https://github.com/qbcore-framework/qb-core)
- [`ox_target`](https://github.com/overextended/ox_target)
- [`qb-input`](https://github.com/qbcore-framework/qb-input)

---

## ⚙️ Configuração

### Exemplo de `config.lua`

```lua
Config = {}

Config.PoliceJob = 'police'

Config.Locale = {
    no_player_nearby = 'Nenhum jogador próximo.',
    enter_amount = 'Digite o valor da multa',
    invalid_amount = 'Valor inválido.',
    cancel = 'Aplicação da multa cancelada.',
    fine_received = 'Você recebeu uma multa de $%s'
}

📄 Licença

Uso livre para servidores FiveM.
Modificações são permitidas. Créditos são apreciados ❤️