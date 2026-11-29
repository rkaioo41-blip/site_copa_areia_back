# Dados pessoais e segredos nunca vão para os logs.
Rails.application.config.filter_parameters += [
  :senha, :password, :token, :authorization,
  :nome, :whatsapp, :idade, :altura_cm, :peso_kg,
  :problema_respiratorio, :contato_emergencia
]
