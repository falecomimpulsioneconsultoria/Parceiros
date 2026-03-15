import { useState } from 'react';
import { 
  DndContext, 
  closestCenter,
  KeyboardSensor,
  PointerSensor,
  useSensor,
  useSensors,
  DragEndEvent,
  DragOverEvent
} from '@dnd-kit/core';
import { 
  arrayMove,
  SortableContext,
  sortableKeyboardCoordinates,
  verticalListSortingStrategy,
} from '@dnd-kit/sortable';
import { KanbanColumn } from './KanbanColumn';

const initialColumns = [
  { id: 'novo', title: 'Novo Lead' },
  { id: 'contato', title: 'Em Contato' },
  { id: 'proposta', title: 'Proposta Enviada' },
  { id: 'negociacao', title: 'Em Negociação' },
  { id: 'fechado_ganho', title: 'Fechado Ganho' },
  { id: 'fechado_perdido', title: 'Fechado Perdido' },
];

const initialItems = [
  { id: '1', columnId: 'novo', title: 'João Silva - Financiamento', value: 350000 },
  { id: '2', columnId: 'contato', title: 'Maria Souza - Consórcio', value: 80000 },
  { id: '3', columnId: 'proposta', title: 'Empresa X - Crédito PJ', value: 150000 },
];

export function KanbanBoard() {
  const [items, setItems] = useState(initialItems);

  const sensors = useSensors(
    useSensor(PointerSensor, {
      activationConstraint: {
        distance: 5,
      },
    }),
    useSensor(KeyboardSensor, {
      coordinateGetter: sortableKeyboardCoordinates,
    })
  );

  function handleDragOver(event: DragOverEvent) {
    const { active, over } = event;
    if (!over) return;

    const activeId = active.id;
    const overId = over.id;

    if (activeId === overId) return;

    const isActiveTask = active.data.current?.type === 'Task';
    const isOverTask = over.data.current?.type === 'Task';
    const isOverColumn = over.data.current?.type === 'Column';

    if (!isActiveTask) return;

    if (isActiveTask && isOverTask) {
      setItems((items) => {
        const activeIndex = items.findIndex((t) => t.id === activeId);
        const overIndex = items.findIndex((t) => t.id === overId);

        if (items[activeIndex].columnId !== items[overIndex].columnId) {
          const newItems = [...items];
          newItems[activeIndex].columnId = items[overIndex].columnId;
          return arrayMove(newItems, activeIndex, overIndex);
        }

        return arrayMove(items, activeIndex, overIndex);
      });
    }

    if (isActiveTask && isOverColumn) {
      setItems((items) => {
        const activeIndex = items.findIndex((t) => t.id === activeId);
        const newItems = [...items];
        newItems[activeIndex].columnId = overId as string;
        return arrayMove(newItems, activeIndex, activeIndex);
      });
    }
  }

  function handleDragEnd(event: DragEndEvent) {
    const { active, over } = event;
    if (!over) return;

    const activeId = active.id;
    const overId = over.id;

    if (activeId === overId) return;

    setItems((items) => {
      const activeIndex = items.findIndex((t) => t.id === activeId);
      const overIndex = items.findIndex((t) => t.id === overId);
      return arrayMove(items, activeIndex, overIndex);
    });
  }

  return (
    <div className="h-full flex flex-col">
      <div className="mb-6">
        <h1 className="text-2xl font-bold text-gray-900">Kanban de Negócios</h1>
        <p className="text-sm text-gray-500">Arraste os cards para atualizar o status das negociações.</p>
      </div>
      
      <div className="flex-1 overflow-x-auto">
        <div className="flex space-x-4 min-w-max pb-4 h-full">
          <DndContext 
            sensors={sensors}
            collisionDetection={closestCenter}
            onDragOver={handleDragOver}
            onDragEnd={handleDragEnd}
          >
            {initialColumns.map((col) => (
              <KanbanColumn 
                key={col.id} 
                column={col} 
                items={items.filter(item => item.columnId === col.id)} 
              />
            ))}
          </DndContext>
        </div>
      </div>
    </div>
  );
}
