# Two people in a Secret Santa who won't draw each other, either way round. A couple, for example.
class SecretSanta::Exclusion < ApplicationRecord
  belongs_to :secret_santa
  belongs_to :participant
  belongs_to :other_participant, class_name: "SecretSanta::Participant"

  # Stored the same way round whichever order they were picked in, so a pair can only be added once
  before_validation :order_pair

  validate :different_people, :new_pair

  # In alphabetical order, as the pair is stored in order of id
  def names
    [ participant.name, other_participant.name ].sort_by(&:downcase).join(" and ")
  end

  private

  def order_pair
    if participant_id && other_participant_id && participant_id > other_participant_id
      self.participant, self.other_participant = other_participant, participant
    end
  end

  def different_people
    errors.add(:base, "Pick two different people") if participant_id && participant_id == other_participant_id
  end

  def new_pair
    if self.class.where(participant_id: participant_id, other_participant_id: other_participant_id).excluding(self).exists?
      errors.add(:base, "#{names} are already kept apart")
    end
  end
end
