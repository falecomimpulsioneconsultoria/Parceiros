import { useSortable } from '@dnd-kit/sortable';
import { CSS } from '@dnd-kit/utilities';
import { MoreVertical, Clock } from 'lucide-react';

interface CardProps {
  item: { id: string; title: string; value: number; columnId: string };
}

export function KanbanCard({ item }: CardProps) {
  const {
    attributes,
    listeners,
    setNodeRef,
    transform,
    transition,
    isDragging,
  } = useSortable({ 
    id: item.id,
    data: {
      type: 'Task',
      item,
    }
  });

  const style = {
    transform: CSS.Transform.toString(transform),
    transition,
  };

  return (
    <div
      ref={setNodeRef}
      style={style}
      {...attributes}
      {...listeners}
      className={`bg-white p-4 rounded-lg shadow-sm border border-gray-200 mb-3 cursor-grab active:cursor-grabbing ${
        isDragging ? 'opacity-50 shadow-md ring-2 ring-indigo-500' : 'hover:shadow-md'
      }`}
    >
      <div className="flex justify-between items-start">
        <h4 className="font-medium text-gray-900 text-sm leading-snug">{item.title}</h4>
        <button className="text-gray-400 hover:text-gray-600 focus:outline-none">
          <MoreVertical className="h-4 w-4" />
        </button>
      </div>
      
      <div className="mt-3 flex items-center justify-between">
        <span className="text-sm font-semibold text-indigo-600">
          R$ {item.value.toLocaleString('pt-BR', { minimumFractionDigits: 2 })}
        </span>
        <div className="flex items-center text-xs text-gray-500">
          <Clock className="h-3 w-3 mr-1" />
          Hoje
        </div>
      </div>
    </div>
  );
}
