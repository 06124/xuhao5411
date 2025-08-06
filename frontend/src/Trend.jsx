import { useEffect, useState } from 'react';
import axios from 'axios';
import { LineChart, Line, XAxis, YAxis, CartesianGrid, Tooltip, Legend, ResponsiveContainer } from 'recharts';

export default function Trend() {
  const [trends, setTrends] = useState([]);

  useEffect(() => {
    axios.get('http://localhost:8000/api/trend').then(r => setTrends(r.data));
  }, []);

  // 把后端数据转成 Recharts 格式
  const chartData = (() => {
    if (!trends.length) return [];
    const dates = trends[0].data.map(d => d.date);
    return dates.map(date => {
      const point = { date };
      trends.forEach(city => {
        const record = city.data.find(d => d.date === date);
        point[`${city.name}_min`] = record?.temp_min;
        point[`${city.name}_max`] = record?.temp_max;
      });
      return point;
    });
  })();

  return (
    <div style={{ padding: 20 }}>
      <h2>趋势图全览（未来 5 天）</h2>
      <ResponsiveContainer width="100%" height={400}>
        <LineChart data={chartData}>
          <CartesianGrid strokeDasharray="3 3" />
          <XAxis dataKey="date" />
          <YAxis label={{ value: '温度 °C', angle: -90, position: 'insideLeft' }} />
          <Tooltip />
          <Legend />
          {trends.map(city => [
            <Line
              key={`${city.id}-min`}
              type="monotone"
              dataKey={`${city.name}_min`}
              name={`${city.name} 最低`}
              stroke="#8884d8"
            />,
            <Line
              key={`${city.id}-max`}
              type="monotone"
              dataKey={`${city.name}_max`}
              name={`${city.name} 最高`}
              stroke="#82ca9d"
            />
          ])}
        </LineChart>
      </ResponsiveContainer>
    </div>
  );
}
