import { useDroppable } from '@dnd-kit/core';
import { SortableContext, verticalListSortingStrategy } from '@dnd-kit/sortable';
import { KanbanCard } from './KanbanCard';

interface ColumnProps {
  column: { id: string; title: string };
  items: any[];
}

export function KanbanColumn({ column, items }: ColumnProps) {
  const { setNodeRef } = useDroppable({
    id: column.id,
    data: {
      type: 'Column',
      column,
    },
  });

  const totalValue = items.reduce((sum, item) => sum + item.value, 0);

  return (
    <div className="flex flex-col bg-gray-100 rounded-lg w-80 max-h-full">
      <div className="p-4 border-b border-gray-200">
        <div className="flex justify-between items-center">
          <h3 className="font-semibold text-gray-700">{column.title}</h3>
          <span className="bg-gray-200 text-gray-600 py-1 px-2 rounded-full text-xs font-medium">
            {items.length}
          </span>
        </div>
        <div className="mt-1 text-sm text-gray-500 font-medium">
          R$ {totalValue.toLocaleString('pt-BR', { minimumFractionDigits: 2 })}
        </div>
      </div>
      
      <div 
        ref={setNodeRef}
        className="flex-1 p-3 overflow-y-auto min-h-[150px]"
      >
        <SortableContext 
          items={items.map(i => i.id)} 
          strategy={verticalListSortingStrategy}
        >
          {items.map((item) => (
            <KanbanCard key={item.id} item={item} />
          ))}
        </SortableContext>
      </div>
    </div>
  );
}
