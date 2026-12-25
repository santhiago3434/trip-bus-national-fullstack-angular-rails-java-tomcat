class AddOffsetToTrips < ActiveRecord::Migration[7.0]
  def up
    add_column :trips, :departure_offset_minutes, :integer   # minutos a partir de "agora"
    add_column :trips, :duration_minutes, :integer           # duração da viagem

    # Backfill robusto (não depende de created_at):
    # - duração = chegada - partida
    # - offset  = (partida desta - partida mais cedo) + 2 dias de base
    #   → a viagem mais próxima vira "agora + 2 dias", as outras mantêm o espaçamento.
    execute <<~SQL
      UPDATE trips t
      JOIN (SELECT MIN(departure_time) AS min_dep FROM trips) m
      SET t.duration_minutes = TIMESTAMPDIFF(MINUTE, t.departure_time, t.arrival_time),
          t.departure_offset_minutes = TIMESTAMPDIFF(MINUTE, m.min_dep, t.departure_time) + 2880
      WHERE t.departure_time IS NOT NULL AND t.arrival_time IS NOT NULL
    SQL
  end

  def down
    remove_column :trips, :departure_offset_minutes
    remove_column :trips, :duration_minutes
  end
end
