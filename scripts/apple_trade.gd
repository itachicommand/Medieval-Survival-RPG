extends Node
class_name AppleTrade

signal trade_message(message: String)

func offer_apple(price: int) -> void:
	if GameState.apples <= 0:
		trade_message.emit("Você não tem maçãs para vender.")
		return
	if not [5, 10, 40, 99].has(price):
		trade_message.emit("Escolha um preço válido: 5, 10, 40 ou 99 moedas.")
		return
	var reaction := randf()
	if price <= 10 or reaction < 0.35:
		GameState.sell_apple(price)
		trade_message.emit("O comprador aceitou a oferta de %d moedas." % price)
	elif reaction < 0.75:
		trade_message.emit("O comprador reclamou: 'Está caro! Faça um desconto.'")
	else:
		trade_message.emit("O comprador foi embora resmungando: '@!?#!'")
