# Plurais em português (o Rails usa as regras do inglês por padrão).
ActiveSupport::Inflector.inflections(:en) do |inflect|
  inflect.irregular "administrador", "administradores"
  inflect.irregular "atleta", "atletas" # sem isto o Rails procura a tabela "atleta" (regra do inglês para "data")
  inflect.irregular "auditoria", "auditorias" # idem: o Rails deixaria "auditoria" sem plural
  inflect.irregular "configuracao", "configuracoes"
  inflect.irregular "inscricao", "inscricoes"
  inflect.irregular "sessao", "sessoes"
  inflect.irregular "situacao", "situacoes"
end
