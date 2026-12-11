require 'spec_helper'

RSpec.describe RailsArchiver::Unarchiver do
  let(:unarchiver) { described_class.new(nil, logger: Logger.new(nil)) }
  let(:model_class) { double('ModelClass', attribute_types: {}) }
  let(:model) { double('Model', class: model_class) }

  def association(name, foreign_key, polymorphic:, klass: nil)
    double(name, name: name, foreign_key: foreign_key, polymorphic?: polymorphic,
                 klass: klass, association_primary_key: 'id')
  end

  describe '#_assign_attributes' do
    it 'replaces the foreign key of a belongs_to with the parent record' do
      parent = double('Parent')
      parent_class = double('ParentClass')
      allow(parent_class).to receive(:find_by).with('id' => 5).and_return(parent)
      allow(model_class).to receive(:reflect_on_all_associations).with(:belongs_to).
        and_return([association(:owner, 'owner_id', polymorphic: false, klass: parent_class)])
      allow(model).to receive(:attributes=)

      unarchiver.send(:_assign_attributes, model, { 'owner_id' => 5 })

      expect(model).to have_received(:attributes=).with({ 'owner_id' => 5, owner: parent }, false)
    end

    it 'skips polymorphic belongs_to associations' do
      assoc = association(:attachable, 'attachable_id', polymorphic: true)
      allow(assoc).to receive(:klass).
        and_raise(ArgumentError, 'Polymorphic associations do not support computing the class.')
      allow(model_class).to receive(:reflect_on_all_associations).with(:belongs_to).
        and_return([assoc])
      allow(model).to receive(:attributes=)
      attrs = { 'attachable_id' => 5, 'attachable_type' => 'Track' }

      unarchiver.send(:_assign_attributes, model, attrs)

      expect(model).to have_received(:attributes=).
        with({ 'attachable_id' => 5, 'attachable_type' => 'Track' }, false)
    end
  end
end
